import 'package:dio/dio.dart';

class NetworkExceptions {

  static String getErrorMessage(DioException error) {

    switch (error.type) {

      case DioExceptionType.connectionTimeout:
        return "Connection timeout. Please try again.";

      case DioExceptionType.sendTimeout:
        return "Request timeout.";

      case DioExceptionType.receiveTimeout:
        return "Server is taking too long to respond.";

      case DioExceptionType.connectionError:
        final msg = (error.message ?? '').toLowerCase();
        if (msg.contains('reset') || msg.contains('broken pipe')) {
          return "Server closed the connection. Wait a few seconds and try again.";
        }
        return "Could not reach server. Check internet and try again.";

      case DioExceptionType.badResponse:
        return _handleStatusCode(error.response?.statusCode);

      case DioExceptionType.cancel:
        return "Request was cancelled.";

      case DioExceptionType.unknown:
        return "No internet connection.";

      default:
        return "Something went wrong.";
    }
  }

  static String _handleStatusCode(int? statusCode) {

    switch (statusCode) {

      case 400:
        return "Bad request.";

      case 401:
        return "Unauthorized. Please login again.";

      case 403:
        return "Forbidden request.";

      case 404:
        return "Resource not found.";

      case 500:
        return "Internal server error.";

      case 502:
        return "Bad gateway.";

      default:
        return "Something went wrong.";
    }
  }
}
