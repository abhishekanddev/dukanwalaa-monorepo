import 'dart:async';

import 'package:dio/dio.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/env/env.dart';
import 'package:dukannwalaa/exceptions/api_exceptions.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/services/request_manager.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/network_manager.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:get/get.dart';

class ApiService {
  static final String baseUrlV1 = Env.baseUrlV1;
  final RequestManager _requestManager;
  bool _isMaintenanceScreenVisible = false;
  bool _isNoInternetScreenVisible = false;

  ApiService._internal()
      : _requestManager = RequestManager(baseUrl: Env.baseUrlV1) {
    _initializeInterceptors();
  }

  static final ApiService instance = ApiService._internal();

  Future<bool> checkServerHealth() async {
    try {
      final response = await _requestManager.execute<Map<String, dynamic>>(
        method: 'GET',
        endpoint: 'healthcheck',
      );

      // ignore: unnecessary_null_comparison
      return response != null;
    } catch (e) {
      kPrint('Health check failed: $e');
      return false;
    }
  }

  void _showMaintenanceScreen(String message) {
    if (!_isMaintenanceScreenVisible &&
        !Get.currentRoute.contains(Routes.maintenance)) {
      _isMaintenanceScreenVisible = true;
      _requestManager.cancelAllRequests();

      Get.toNamed(
        Routes.maintenance,
        arguments: message,
        preventDuplicates: true,
      )?.then((_) {
        _isMaintenanceScreenVisible = false;
        _requestManager.setMaintenanceMode(false);
      });
    }
  }

  void _showNoInternetScreen() {
    if (!_isNoInternetScreenVisible &&
        !Get.currentRoute.contains(Routes.noInternet)) {
      _isNoInternetScreenVisible = true;
      _requestManager.cancelAllRequests();

      Get.toNamed(
        Routes.noInternet,
        preventDuplicates: true,
      )?.then((_) {
        _isNoInternetScreenVisible = false;
      });
    }
  }

  void _initializeInterceptors() {
    _requestManager.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            bool isConnected = await NetworkManager.checkInternet();
            if (isConnected == false) {
              _showNoInternetScreen();
              throw ApiException("No internet connection.");
            }
            final token =
                CacheManager().readString(key: CacheManager.authToken);
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }

            kPrint('Request: ${options.method} ${options.uri}');
            kPrint('Headers: ${options.headers}');
            kPrint('Data: ${options.data}');

            return handler.next(options);
          } catch (e) {
            kPrint('Request error: $e');
            return handler.reject(
              DioException(
                requestOptions: options,
                error: e.toString(),
              ),
            );
          }
        },
        onResponse: (response, handler) {
          kPrint('Response: ${response.statusCode} ${response.statusMessage}');
          kPrint('Data: ${response.data}');

          final responseData = response.data;
          if (responseData != null &&
              responseData is String &&
              (responseData.contains('502 Bad Gateway') ||
                  responseData.contains('maintenance'))) {
            _showMaintenanceScreen(
                'We are currently performing maintenance. Please try again later.');
            _requestManager.setMaintenanceMode(true);
            return handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                error: 'Maintenance mode',
                response: response,
              ),
            );
          }

          return handler.next(response);
        },
        onError: (error, handler) async {
          kPrint(
              'Error: ${error.response?.statusCode} ${error.response?.statusMessage}');
          kPrint('Error Data: ${error.response?.data}');

          final errorResponse = error.response;
          final errorData = errorResponse?.data;
          if (errorResponse?.statusCode == 502 ||
              (errorData != null &&
                  errorData is String &&
                  errorData.contains('maintenance'))) {
            _showMaintenanceScreen(
                'Server is temporarily unavailable. Please try again later.');
            _requestManager.setMaintenanceMode(true);
            return handler.reject(error);
          }
          if (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout ||
              error.type == DioExceptionType.sendTimeout ||
              error.type == DioExceptionType.connectionError) {
            _showNoInternetScreen();
            return handler.reject(error);
          }

          if (error.response?.statusCode == 401) {
            try {
              showSnackBar('Yor session is expire, Please login again');
              logout();
              // await AuthService.refreshToken();
              // final retryRequest = error.requestOptions;
              // retryRequest.headers['Authorization'] =
              //     'Bearer ${AuthService.token}';
              // final response = await _requestManager.dio.fetch(retryRequest);
              // return handler.resolve(response);
            } catch (e) {
              kPrint('Token refresh failed: $e');
              return handler.reject(error);
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<dynamic> getRequest({
    required String endpoint,
    Map<String, dynamic>? queryParams,
    bool isMessageVisible = false,
    bool forceRefresh = false,
    Options? options
  }) async {
    return _requestManager.execute(
      method: 'GET',
      endpoint: endpoint,
      queryParams: queryParams,
      isMessageVisible: isMessageVisible,
      forceRefresh: forceRefresh,
      options:options
    );
  }

  Future<dynamic> postRequest(
      {required String endpoint,
      required Map<String, dynamic> data,
      bool isMessageVisible = false}) async {
    return _requestManager.execute(
      method: 'POST',
      endpoint: endpoint,
      data: data,
      isMessageVisible: isMessageVisible,
    );
  }

  Future<dynamic> putRequest(
      {required String endpoint,
      required Map<String, dynamic> data,
      bool isMessageVisible = false}) async {
    return _requestManager.execute(
      method: 'PUT',
      endpoint: endpoint,
      data: data,
      isMessageVisible: isMessageVisible,
    );
  }

  Future<dynamic> deleteRequest({
    required String endpoint,
    Map<String, dynamic>? queryParams,
  }) async {
    return _requestManager.execute(
      method: 'DELETE',
      endpoint: endpoint,
      queryParams: queryParams,
    );
  }

  // Helper method to clear cache for specific endpoint
  void clearCacheForEndpoint(String endpoint,
      [Map<String, dynamic>? queryParams]) {
    _requestManager.clearCacheForEndpoint(endpoint, queryParams);
  }

  // Helper method to clear all cache
  void clearAllCache() {
    _requestManager.clearCache();
  }
}
