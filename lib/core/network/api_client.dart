import 'package:dio/dio.dart';
import 'package:showit/core/network/api_endpoints.dart';
import 'dio_interceptor.dart';

class ApiClient {

  late Dio dio;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "User-Agent":
              "Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 "
                  "(KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36 ShowIt/1.0",
        },
      ),
    );

    dio.interceptors.add(DioInterceptor());
  }

  /// GET request
  Future<Response> get(
      String path, {
        Map<String, dynamic>? query,
      }) async {
    return await dio.get(
      path,
      queryParameters: query,
    );
  }

  /// POST request
  Future<Response> post(
      String path, {
        dynamic data,
      }) async {
    return await dio.post(
      path,
      data: data,
    );
  }

  /// PUT request
  Future<Response> put(
      String path, {
        dynamic data,
      }) async {
    return await dio.put(
      path,
      data: data,
    );
  }

  /// DELETE request
  Future<Response> delete(
      String path,
      ) async {
    return await dio.delete(path);
  }
}
