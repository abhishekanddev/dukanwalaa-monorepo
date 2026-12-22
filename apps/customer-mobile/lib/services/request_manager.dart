import 'dart:collection';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:dukannwalaa/services/error_handler.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';

class CacheEntry {
  final dynamic data;
  final DateTime expiryTime;

  CacheEntry(this.data, this.expiryTime);

  bool get isExpired => DateTime.now().isAfter(expiryTime);
}

class _QueuedRequest {
  final String method;
  final String endpoint;
  final Map<String, dynamic>? data;
  final Map<String, dynamic>? queryParams;
  final Completer<dynamic> completer;
  final bool isMessageVisible;
  final bool forceRefresh;
  int retryCount;
  Options? options;

  _QueuedRequest({
    required this.method,
    required this.endpoint,
    this.data,
    this.queryParams,
    required this.completer,
    this.isMessageVisible = false,
    this.forceRefresh = false,
    this.options ,
  }) : retryCount = 0;
}

class RequestManager {
  static RequestManager? _instance;
  static const Duration cacheDuration = Duration(minutes: 5);

  final Queue<_QueuedRequest> _requestQueue = Queue();
  final Map<String, CacheEntry> _cache = {};
  bool _isProcessingQueue = false;
  bool _isInMaintenanceMode = false;
  final Dio dio;

  factory RequestManager({String? baseUrl}) {
    _instance ??= RequestManager._internal(baseUrl: baseUrl);
    return _instance!;
  }

  RequestManager._internal({String? baseUrl})
      : dio = Dio(BaseOptions(
          baseUrl: baseUrl ?? '',
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'Content-Type': 'application/json',
          },
        ));

  String _getCacheKey(String endpoint, Map<String, dynamic>? queryParams) {
    return '$endpoint${queryParams?.toString() ?? ''}';
  }

  void clearCacheForEndpoint(String endpoint,
      [Map<String, dynamic>? queryParams]) {
    final cacheKey = _getCacheKey(endpoint, queryParams);
    _cache.remove(cacheKey);
  }

  void setMaintenanceMode(bool isInMaintenance) {
    _isInMaintenanceMode = isInMaintenance;
    if (!isInMaintenance) {
      _processQueue();
    }
  }

  Future<dynamic> _processGetRequest(_QueuedRequest request) async {
    final cacheKey = _getCacheKey(request.endpoint, request.queryParams);

    if (!request.forceRefresh) {
      final cachedEntry = _cache[cacheKey];
      if (cachedEntry != null && !cachedEntry.isExpired) {
        return cachedEntry.data;
      }
    }

    try {
      final response = await dio.get(
        request.endpoint,
        queryParameters: request.queryParams,
        options: request.options
      );

      final responseData = response.data;
      if (responseData != null) {
        if (responseData is Map<String, dynamic>) {
          if (!request.forceRefresh) {
            _cache[cacheKey] = CacheEntry(
              responseData,
              DateTime.now().add(cacheDuration),
            );
          }

          if (request.isMessageVisible && responseData['message'] != null) {
            showSnackBar(responseData['message'].toString());
          }
        }
        return responseData;
      }
      return null;
    } on DioException catch (e) {
      if (ErrorHandler.shouldRetry(e, request.retryCount)) {
        request.retryCount++;
        await Future.delayed(
            ErrorHandler.getBackoffDuration(request.retryCount));
        return _processGetRequest(request);
      }
      throw ErrorHandler.handleError(e);
    }
  }

  Future<dynamic> _processPostRequest(_QueuedRequest request) async {
    try {
      final response = await dio.post(
        request.endpoint,
        data: request.data,
      );

      final responseData = response.data;
      if (responseData != null) {
        if (responseData is Map<String, dynamic> &&
            request.isMessageVisible &&
            responseData['message'] != null) {
          showSnackBar(responseData['message'].toString());
        }
        return responseData;
      }
      return null;
    } on DioException catch (e) {
      if (ErrorHandler.shouldRetry(e, request.retryCount)) {
        request.retryCount++;
        await Future.delayed(
            ErrorHandler.getBackoffDuration(request.retryCount));
        return _processPostRequest(request);
      }
      throw ErrorHandler.handleError(e);
    }
  }

  Future<dynamic> _processPutRequest(_QueuedRequest request) async {
    try {
      final response = await dio.put(
        request.endpoint,
        data: request.data,
      );

      final responseData = response.data;
      if (responseData != null) {
        if (responseData is Map<String, dynamic> &&
            request.isMessageVisible &&
            responseData['message'] != null) {
          showSnackBar(responseData['message'].toString());
        }
        return responseData;
      }
      return null;
    } on DioException catch (e) {
      if (ErrorHandler.shouldRetry(e, request.retryCount)) {
        request.retryCount++;
        await Future.delayed(
            ErrorHandler.getBackoffDuration(request.retryCount));
        return _processPutRequest(request);
      }
      throw ErrorHandler.handleError(e);
    }
  }

  Future<dynamic> _processDeleteRequest(_QueuedRequest request) async {
    try {
      final response = await dio.delete(
        request.endpoint,
        queryParameters: request.queryParams,
      );
      return response.data;
    } on DioException catch (e) {
      if (ErrorHandler.shouldRetry(e, request.retryCount)) {
        request.retryCount++;
        await Future.delayed(
            ErrorHandler.getBackoffDuration(request.retryCount));
        return _processDeleteRequest(request);
      }
      throw ErrorHandler.handleError(e);
    }
  }

  Future<void> _processQueue() async {
    if (_requestQueue.isEmpty || _isProcessingQueue || _isInMaintenanceMode) {
      return;
    }

    _isProcessingQueue = true;

    while (_requestQueue.isNotEmpty) {
      final request = _requestQueue.first;

      try {
        dynamic result;
        switch (request.method.toUpperCase()) {
          case 'GET':
            result = await _processGetRequest(request);
            break;
          case 'POST':
            result = await _processPostRequest(request);
            break;
          case 'PUT':
            result = await _processPutRequest(request);
            break;
          case 'DELETE':
            result = await _processDeleteRequest(request);
            break;
          default:
            throw Exception('Unsupported HTTP method: ${request.method}');
        }
        request.completer.complete(result);
      } catch (e) {
        request.completer.completeError(e);
      } finally {
        _requestQueue.removeFirst();
      }
    }

    _isProcessingQueue = false;
  }

  Future<T> execute<T>({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,
    bool isMessageVisible = false,
    bool forceRefresh = false,
    Options? options
  }) {
    final completer = Completer<T>();
    final request = _QueuedRequest(
      method: method,
      endpoint: endpoint,
      data: data,
      queryParams: queryParams,
      completer: completer,
      isMessageVisible: isMessageVisible,
      forceRefresh: forceRefresh,
      options : options
    );

    _requestQueue.add(request);
    if (!_isProcessingQueue && !_isInMaintenanceMode) {
      _processQueue();
    }
    return completer.future;
  }

  void clearCache() {
    _cache.clear();
  }

  void cancelAllRequests() {
    _requestQueue.clear();
    _isProcessingQueue = false;
  }
}
