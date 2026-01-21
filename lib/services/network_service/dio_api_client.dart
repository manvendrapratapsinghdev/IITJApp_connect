import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/material.dart';
import '../../constants/api_constants.dart';
import '../../main.dart';
import '../notification_manager.dart';
import '../Session/device_token_service.dart';
import '../Session/session_manager.dart';
import 'dio_api_error_handler.dart';
import 'simple_cache.dart';
import 'cache.dart';

class DioApiClient {
  static DioApiClient? _instance;
  static DioApiClient get instance => _instance ??= DioApiClient._();

  late final Dio _dio;
  static bool _isLoggingOut = false;

  DioApiClient._() {
    _initializeDio();
  }

  void _initializeDio() {
    _dio = Dio(_createBaseOptions());

    // Add interceptors in order
    _dio.interceptors.addAll([
      _createHeaderInterceptor(),
      _createLogoutRequiredInterceptor(),
      DioApiErrorHandler.instance.createErrorInterceptor(),
      _createLogInterceptor(),
    ]);
  }

  /// GET request with cache support using CacheOptions
  Future<ApiResponse> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    CacheOptions? cacheOptions,
    CancelToken? cancelToken,
  }) async {
    try {
      // Extract cache settings from CacheOptions
      final useCache = _shouldUseCache(cacheOptions);
      final cacheDuration = _getCacheDuration(cacheOptions);
      final forceRefresh = _shouldForceRefresh(cacheOptions);

      // Generate cache key
      final cacheKey =
          SimpleCache.instance.generateKey('GET', endpoint, queryParameters);

      // Handle cache based on policy
      if (useCache) {
        final cachedData =
            SimpleCache.instance.get<Map<String, dynamic>>(cacheKey);

        // Handle different cache policies
        if (cacheOptions?.policy == CachePolicy.forceCache &&
            cachedData != null) {
          // Force cache: return cached data even if expired
          debugPrint(
              '📦 [DioApiClient] 🟢 FORCE CACHE - Response served from cache');
          return ApiResponse(
            statusCode: 200,
            headers: {},
            body: jsonEncode(cachedData),
            isSuccessful: true,
            data: cachedData,
          );
        } else if (!forceRefresh && cachedData != null) {
          // Normal cache hit: return cached data if not expired (SimpleCache handles expiry)
          debugPrint(
              '📦 [DioApiClient] 🟢 CACHE HIT - Response served from cache');
          return ApiResponse(
            statusCode: 200,
            headers: {},
            body: jsonEncode(cachedData),
            isSuccessful: true,
            data: cachedData,
          );
        }
        // If forceRefresh or cache miss, continue to network request
      }

      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );

      debugPrint(
          '🌐 [DioApiClient] 🔴 NETWORK REQUEST - Fresh data from server');

      // Store in cache if successful and cache is enabled
      if (useCache && response.statusCode == 200 && response.data != null) {
        SimpleCache.instance.store(
          cacheKey,
          response.data,
          ttl: cacheDuration,
        );
      }

      return _createApiResponse(response);
    } on DioException catch (e) {
      return DioApiErrorHandler.instance.createErrorResponse(e);
    }
  }

  /// POST request
  Future<ApiResponse> post(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );

      return _createApiResponse(response);
    } on DioException catch (e) {
      return DioApiErrorHandler.instance.createErrorResponse(e);
    }
  }

  /// PUT request
  Future<ApiResponse> put(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );

      return _createApiResponse(response);
    } on DioException catch (e) {
      return DioApiErrorHandler.instance.createErrorResponse(e);
    }
  }

  /// DELETE request
  Future<ApiResponse> delete(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );

      return _createApiResponse(response);
    } on DioException catch (e) {
      return DioApiErrorHandler.instance.createErrorResponse(e);
    }
  }

  BaseOptions _createBaseOptions() {
    return BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: _buildDefaultHeaders(),
      followRedirects: true,
      maxRedirects: 3,
      validateStatus: (status) => true, // Accept all status codes
    );
  }

  /// Create ApiResponse from Dio response
  ApiResponse _createApiResponse(Response response) {
    return ApiResponse(
      statusCode: response.statusCode ?? 200,
      headers: response.headers.map
          .map((key, value) => MapEntry(key, value.join(', '))),
      body: response.data is String ? response.data : jsonEncode(response.data),
      isSuccessful: response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300,
      data: response.data,
    );
  }

  /// Build default headers for requests
  Map<String, String> _buildDefaultHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Accept-Encoding': 'gzip, deflate, br',
      'Authorization': 'Bearer ${SessionManager.instance.authToken ?? ''}',
    };
    debugPrint('🟢 [DioApiClient] Request headers: $headers');
    debugPrint(
        '🟢 [DioApiClient] Request userData: ${SessionManager.instance.authToken}');
    return headers;
  }

  /// Create interceptor to handle logout_required flag from API
  InterceptorsWrapper _createLogoutRequiredInterceptor() {
    return InterceptorsWrapper(
      onResponse: (response, handler) async {
        try {
          
          
          Map<String, dynamic>? data;
          
          // Handle different response data types
          if (response.data is Map<String, dynamic>) {
            data = response.data as Map<String, dynamic>;
          } else if (response.data is String) {
            // Try to parse JSON string
            try {
              data = jsonDecode(response.data as String) as Map<String, dynamic>;
            } catch (_) {
              // Ignore parse errors
            }
          }
          
          if (data != null && data['logout_required'] == true && !_isLoggingOut) {
            // Skip logout check for device token endpoint
          final requestPath = response.requestOptions.path;
          if (requestPath.contains('/device-token')) {
            debugPrint('⏭️ [LogoutInterceptor] Skipping logout check for device-token endpoint');
            handler.next(response);
            return;
          }
            // Set flag to prevent duplicate logout attempts
            _isLoggingOut = true;
            
            // Clear all session data
            await SessionManager.instance.clearSession();
            await ApiCacheConfigs.clearAllCache();
            await DeviceTokenService.instance.clearToken();
            
            // Get context from global navigator key
            final context = MyApp.navigatorKey.currentContext;
            
            // Show error notification to user
            if (context != null) {
              NotificationManager.instance.show(
                context: context,
                title: 'Session Expired',
                message: 'Your session has expired. Please log in again.',
                type: 'error',
                displayDuration: const Duration(seconds: 4),
              );
            }
            
            // Navigate to login screen
            final navigatorKey = MyApp.navigatorKey;
            if (navigatorKey.currentState != null) {
              navigatorKey.currentState!.pushNamedAndRemoveUntil(
                '/login',
                (route) => false,
              );
            }
            
            // Reset flag after navigation
            _isLoggingOut = false;
            
            // Reject the response to prevent it from showing as success
            handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                response: response,
                type: DioExceptionType.badResponse,
                error: 'Session expired',
              ),
            );
            return;
          }
        } catch (_) {
          // Reset flag on error
          _isLoggingOut = false;
        }
        
        // Continue with the response
        handler.next(response);
      },
    );
  }

  /// Create header interceptor to add dynamic headers
  InterceptorsWrapper _createHeaderInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        // Add or update headers dynamically for each request
        final token = SessionManager.instance.authToken;
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        // Add other dynamic headers if needed
        options.headers['X-Request-ID'] =
            DateTime.now().millisecondsSinceEpoch.toString();
        options.headers['X-App-Version'] =
            '1.0.0'; // You can get this from package_info

        debugPrint(
            '🟢 [HeaderInterceptor] Request headers: ${options.headers}');
        handler.next(options);
      },
    );
  }

  LogInterceptor _createLogInterceptor() {
    return LogInterceptor(
      requestHeader: false, // Don't log headers to avoid token exposure
      requestBody: true,
      responseHeader: false,
      responseBody: true,
      error: true,
      logPrint: (log) {
        // Custom log formatting
        debugPrint('🌐 Dio: $log');
      },
    );
  }

  /// Helper method to determine if cache should be used
  bool _shouldUseCache(CacheOptions? cacheOptions) {
    if (cacheOptions == null) return true; // Default to cache enabled

    // Check cache policy to determine if caching is enabled
    switch (cacheOptions.policy) {
      case CachePolicy.noCache:
        return false;
      case CachePolicy.request:
      case CachePolicy.refresh:
      case CachePolicy.refreshForceCache:
      case CachePolicy.forceCache:
        return true;
    }
  }

  /// Helper method to get cache duration from CacheOptions
  Duration _getCacheDuration(CacheOptions? cacheOptions) {
    if (cacheOptions?.maxStale != null) {
      return cacheOptions!.maxStale!;
    }
    return const Duration(hours: 1); // Default duration
  }

  /// Helper method to determine if should force refresh
  bool _shouldForceRefresh(CacheOptions? cacheOptions) {
    if (cacheOptions == null) return false;

    return cacheOptions.policy == CachePolicy.refreshForceCache ||
        cacheOptions.policy == CachePolicy.refresh;
  }

  /// GET request with cache disabled (always fetch from network)
  Future<ApiResponse> getFresh(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    return get(
      endpoint,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      cacheOptions: ApiCacheConfigs.noCache,
    );
  }

  /// GET request with medium term cache
  Future<ApiResponse> getCached(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    CacheOptions? cacheOptions,
  }) async {
    return get(
      endpoint,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      cacheOptions: cacheOptions ?? ApiCacheConfigs.mediumTerm,
    );
  }

  /// Clear all cache
  Future<void> clearCache() async {
    try {
      SimpleCache.instance.clear();
      debugPrint('✅ [DioApiClient] Cache cleared successfully');
    } catch (e) {
      debugPrint('❌ [DioApiClient] Failed to clear cache: $e');
    }
  }
}
