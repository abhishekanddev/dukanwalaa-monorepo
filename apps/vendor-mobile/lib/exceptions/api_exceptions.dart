import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;

  ApiException(this.message);

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return ApiException("Connection timeout.");
      case DioExceptionType.sendTimeout:
        return ApiException("Request send timeout.");
      case DioExceptionType.receiveTimeout:
        return ApiException("Response timeout.");
      case DioExceptionType.badResponse:
        return ApiException(
            "Server error: ${e.response?.data['message'] ?? 'Unknown error'}");
      case DioExceptionType.cancel:
        return ApiException("Request canceled.");
      case DioExceptionType.connectionError:
        return ApiException("Connection error.");
      case DioExceptionType.unknown:
      default:
        return ApiException(e.error.toString() == ""
            ? "Unexpected error occurred."
            : e.error.toString());
    }
  }

  @override
  String toString() => message;
}
