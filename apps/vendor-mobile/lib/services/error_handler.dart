import 'package:dio/dio.dart';
import 'package:vendor/utils/utility.dart';
import '../exceptions/api_exceptions.dart';

class ErrorHandler {
  static const int maxRetries = 3;
  static const Duration initialRetryDelay = Duration(seconds: 1);

  static Duration getBackoffDuration(int retryCount) {
    return initialRetryDelay * (1 << (retryCount - 1)); // Exponential backoff
  }

  static bool shouldRetry(DioException error, int currentRetry) {
    if (currentRetry >= maxRetries) return false;

    return error.response?.statusCode == 502 ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout;
  }

  static String getErrorMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.receiveTimeout:
        return 'Server is taking too long to respond. Please try again.';
      case DioExceptionType.sendTimeout:
        return 'Unable to send request. Please check your internet connection.';
      case DioExceptionType.badResponse:
        return _handleResponseError(error.response?.statusCode);
      case DioExceptionType.cancel:
        return 'Request was cancelled';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }

  static String _handleResponseError(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid request. Please check your input.';
      case 401:
        return 'Unauthorized. Please login again.';
      case 403:
        return 'Access denied. You don\'t have permission to access this resource.';
      case 404:
        return 'Resource not found.';
      case 500:
        return 'Internal server error. Please try again later.';
      case 502:
        return 'Server is temporarily unavailable. Please try again later.';
      case 503:
        return 'Service unavailable. Please try again later.';
      default:
        return 'An error occurred. Please try again.';
    }
  }

  static ApiException handleError(DioException error) {
    kPrint(error);
    final message = error.response?.data['message'] ?? getErrorMessage(error);
    return ApiException(message);
  }
}
