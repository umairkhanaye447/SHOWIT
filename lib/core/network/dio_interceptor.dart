import 'package:dio/dio.dart' as dio;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:showit/core/network/api_endpoints.dart';
import 'package:showit/presentation/routes/app_routes.dart';

class DioInterceptor extends dio.Interceptor {

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static String? _cachedToken;
  static bool _tokenLoadedFromStorage = false;
  static final Set<String> _inFlightGetKeys = <String>{};
  static final Map<String, DateTime> _endpointBackoffUntil = <String, DateTime>{};

  static bool _isPublicAuthPath(String path) {
    if (path == ApiEndpoints.login || path == ApiEndpoints.register) return true;
    final p = path.toLowerCase();
    return p.endsWith('/login') || p.endsWith('/register');
  }

  static String _endpointKey(dio.RequestOptions options) {
    return options.path;
  }

  static String _requestKey(dio.RequestOptions options) {
    final query = options.queryParameters;
    final sortedKeys = query.keys.toList()..sort();
    final qp = sortedKeys.map((k) => '$k=${query[k]}').join('&');
    return '${options.method}|${options.path}|$qp';
  }

  /// Call after login, logout, or any token write/delete so the next request re-reads storage.
  static void invalidateTokenCache() {
    _cachedToken = null;
    _tokenLoadedFromStorage = false;
  }

  @override
  Future<void> onRequest(
      dio.RequestOptions options,
      dio.RequestInterceptorHandler handler,
      ) async {
    final method = options.method.toUpperCase();
    final endpoint = _endpointKey(options);
    final reqKey = _requestKey(options);

    final backoffUntil = _endpointBackoffUntil[endpoint];
    if (method == 'GET' &&
        backoffUntil != null &&
        DateTime.now().isBefore(backoffUntil)) {
      handler.reject(
        dio.DioException(
          requestOptions: options,
          type: dio.DioExceptionType.connectionError,
          message: 'Cooling down repeated requests for $endpoint',
        ),
      );
      return;
    }

    if (method == 'GET') {
      if (_inFlightGetKeys.contains(reqKey)) {
        handler.reject(
          dio.DioException(
            requestOptions: options,
            type: dio.DioExceptionType.cancel,
            message: 'Duplicate in-flight GET dropped for ${options.path}',
          ),
        );
        return;
      }
      _inFlightGetKeys.add(reqKey);
      options.extra['request_key'] = reqKey;
    }

    if (_isPublicAuthPath(options.path)) {
      print("REQUEST[${options.method}] => URI: ${options.uri}");
      handler.next(options);
      return;
    }

    if (!_tokenLoadedFromStorage) {
      _cachedToken = await _secureStorage.read(key: "token");
      _tokenLoadedFromStorage = true;
    }

    final token = _cachedToken;

    if (token != null && token.isNotEmpty) {
      options.headers["Authorization"] = "Bearer $token";
    }

    print("REQUEST[${options.method}] => URI: ${options.uri}");

    handler.next(options);
  }

  @override
  void onResponse(
      dio.Response response,
      dio.ResponseInterceptorHandler handler,
      ) {
    final reqKey = response.requestOptions.extra['request_key'];
    if (reqKey is String) {
      _inFlightGetKeys.remove(reqKey);
    }

    print(
        "RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}");

    handler.next(response);
  }

  @override
  Future<void> onError(
      dio.DioException err,
      dio.ErrorInterceptorHandler handler,
      ) async {
    final reqKey = err.requestOptions.extra['request_key'];
    if (reqKey is String) {
      _inFlightGetKeys.remove(reqKey);
    }

    print("ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}");
    print("ERROR[${err.response?.data}]");
    print("ERROR TYPE: ${err.type}");
    print("ERROR MESSAGE: ${err.message}");
    print("STATUS: ${err.response?.statusCode}");
    print("DATA: ${err.response?.data}");
    if (err.type == dio.DioExceptionType.connectionError) {
      _endpointBackoffUntil[_endpointKey(err.requestOptions)] =
          DateTime.now().add(const Duration(seconds: 4));
    }

    /// AUTO LOGOUT WHEN TOKEN EXPIRED (authenticated routes only)
    if (err.response?.statusCode == 401 &&
        !_isPublicAuthPath(err.requestOptions.path)) {

      await _secureStorage.deleteAll();
      invalidateTokenCache();

      /// Prevent multiple redirects
      if (Get.currentRoute != AppRoutes.login) {

        Get.offAllNamed(AppRoutes.login);

        Get.snackbar(
          "Session Expired",
          "Please login again",
        );

      }
    }

    handler.next(err);
  }
}
