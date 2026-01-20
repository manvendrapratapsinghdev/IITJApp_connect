// // lib/network/api_manager.dart
// import 'dart:convert';

// import 'package:dio/dio.dart';
// import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
// import 'package:flutter/material.dart';
// import 'package:student/constants/api_constants.dart';
// import 'package:student/services/Session/session_manager.dart';
// import 'package:student/services/network_service/dio_api_error_handler.dart';
// import 'package:student/services/network_service/simple_cache.dart';
// import 'package:student/services/network_service/cache.dart';

// class ApiManager {
//   static ApiManager? _instance;
//   static ApiManager get instance => _instance ??= ApiManager._();

//   late final Dio _dio;

//   ApiManager._() {
//     // configure Dio
//     _dio = Dio(
//       BaseOptions(
//         baseUrl: ApiConstants.baseUrl,
//         connectTimeout: const Duration(seconds: 30),
//         receiveTimeout: const Duration(seconds: 30),
//         headers: {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json',
//         },
//       ),
//     );

//     // Add simple logging interceptor
//     _dio.interceptors.add(
//       InterceptorsWrapper(
//         onRequest: (options, handler) async {
//           // Add auth header
//           final token = SessionManager.instance.token;
//           if (token != null && token.isNotEmpty) {
//             options.headers['Authorization'] = 'Bearer $token';
//           }

//           debugPrint('� [ApiManager] ${options.method} ${options.path}');
//           handler.next(options);
//         },
//         onResponse: (response, handler) async {
//           print('� [ApiManager] Response ${response.statusCode}');
//           handler.next(response);
//         },
//         onError: (error, handler) async {
//           print('🔴 [ApiManager] Error: ${error.message}');
//           handler.next(error);
//         },
//       ),
//     );
//   }

//   /// GET request with cache support using CacheOptions
//   Future<ApiResponse> get(
//     String endpoint, {
//     Map<String, dynamic>? queryParameters,
//     CancelToken? cancelToken,
//     CacheOptions? cacheOptions,
//   }) async {
//     try {
//       // Extract cache settings from CacheOptions
//       final useCache = _shouldUseCache(cacheOptions);
//       final cacheDuration = _getCacheDuration(cacheOptions);
//       final forceRefresh = _shouldForceRefresh(cacheOptions);

//       // Generate cache key
//       final cacheKey =
//           SimpleCache.instance.generateKey('GET', endpoint, queryParameters);

//       // Handle cache based on policy
//       if (useCache) {
//         final cachedData =
//             SimpleCache.instance.get<Map<String, dynamic>>(cacheKey);

//         // Handle different cache policies
//         if (cacheOptions?.policy == CachePolicy.forceCache &&
//             cachedData != null) {
//           // Force cache: return cached data even if expired
//           debugPrint(
//               '📦 [ApiManager] 🟢 FORCE CACHE - Response served from cache');
//           return ApiResponse(
//             statusCode: 200,
//             headers: {},
//             body: jsonEncode(cachedData),
//             isSuccessful: true,
//             data: cachedData,
//           );
//         } else if (!forceRefresh && cachedData != null) {
//           // Normal cache hit: return cached data if not expired (SimpleCache handles expiry)
//           debugPrint(
//               '📦 [ApiManager] 🟢 CACHE HIT - Response served from cache');
//           return ApiResponse(
//             statusCode: 200,
//             headers: {},
//             body: jsonEncode(cachedData),
//             isSuccessful: true,
//             data: cachedData,
//           );
//         }
//         // If forceRefresh or cache miss, continue to network request
//       }

//       final response = await _dio.get(
//         endpoint,
//         queryParameters: queryParameters,
//         cancelToken: cancelToken,
//       );

//       debugPrint('🌐 [ApiManager] 🔴 NETWORK REQUEST - Fresh data from server');

//       // Store in cache if successful and cache is enabled
//       if (useCache && response.statusCode == 200 && response.data != null) {
//         SimpleCache.instance.store(
//           cacheKey,
//           response.data,
//           ttl: cacheDuration,
//         );
//       }

//       return _createApiResponse(response);
//     } on DioException catch (e) {
//       print('❌ [ApiManager] GET request failed: ${e.message}');
//       return DioApiErrorHandler.instance.createErrorResponse(e);
//     }
//   }

//   /// GET request with cache disabled (always fetch from network)
//   Future<ApiResponse> getFresh(
//     String endpoint, {
//     Map<String, dynamic>? queryParameters,
//     CancelToken? cancelToken,
//   }) async {
//     return get(
//       endpoint,
//       queryParameters: queryParameters,
//       cancelToken: cancelToken,
//       cacheOptions: ApiCacheConfigs.noCache,
//     );
//   }

//   /// GET request with medium term cache
//   Future<ApiResponse> getCached(
//     String endpoint, {
//     Map<String, dynamic>? queryParameters,
//     CancelToken? cancelToken,
//     CacheOptions? cacheOptions,
//   }) async {
//     return get(
//       endpoint,
//       queryParameters: queryParameters,
//       cancelToken: cancelToken,
//       cacheOptions: cacheOptions ?? ApiCacheConfigs.mediumTerm,
//     );
//   }

//   /// Helper method to determine if cache should be used
//   bool _shouldUseCache(CacheOptions? cacheOptions) {
//     if (cacheOptions == null) return true; // Default to cache enabled

//     // Check cache policy to determine if caching is enabled
//     switch (cacheOptions.policy) {
//       case CachePolicy.noCache:
//         return false;
//       case CachePolicy.request:
//       case CachePolicy.refresh:
//       case CachePolicy.refreshForceCache:
//       case CachePolicy.forceCache:
//         return true;
//     }
//   }

//   /// Helper method to get cache duration from CacheOptions
//   Duration _getCacheDuration(CacheOptions? cacheOptions) {
//     if (cacheOptions?.maxStale != null) {
//       return cacheOptions!.maxStale!;
//     }
//     return const Duration(hours: 1); // Default duration
//   }

//   /// Helper method to determine if should force refresh
//   bool _shouldForceRefresh(CacheOptions? cacheOptions) {
//     if (cacheOptions == null) return false;

//     return cacheOptions.policy == CachePolicy.refreshForceCache ||
//         cacheOptions.policy == CachePolicy.refresh;
//   }

//   /// Clear all cache
//   Future<void> clearCache() async {
//     try {
//       SimpleCache.instance.clear();
//       print('✅ [ApiManager] Cache cleared successfully');
//     } catch (e) {
//       print('❌ [ApiManager] Failed to clear cache: $e');
//     }
//   }

//   /// Test cache functionality - call this method twice to see caching in action
//   Future<void> testCache() async {
//     print('🧪 [ApiManager] ======= CACHE TEST START =======');

//     // Clear cache first
//     await clearCache();
//     await Future.delayed(Duration(milliseconds: 100));

//     // First request - should hit network
//     print('🌐 [Test] Making first request (should go to network)...');
//     final start1 = DateTime.now();
//     final response1 = await get(
//       '/api/stream/posts',
//       queryParameters: {'page': 1, 'limit': 3},
//       cacheOptions: ApiCacheConfigs.mediumTerm,
//     );
//     final duration1 = DateTime.now().difference(start1);
//     print('⏱️ [Test] First request took: ${duration1.inMilliseconds}ms');

//     // Wait a small moment to ensure first request is complete
//     await Future.delayed(Duration(milliseconds: 500));

//     // Second request - should hit cache
//     print('📦 [Test] Making second request (should use cache)...');
//     final start2 = DateTime.now();
//     final response2 = await get(
//       '/api/stream/posts',
//       queryParameters: {'page': 1, 'limit': 3},
//       cacheOptions: ApiCacheConfigs.mediumTerm,
//     );
//     final duration2 = DateTime.now().difference(start2);
//     print('⏱️ [Test] Second request took: ${duration2.inMilliseconds}ms');

//     // Compare response times and data
//     print('📊 [Test] Response1 success: ${response1.isSuccessful}');
//     print('📊 [Test] Response2 success: ${response2.isSuccessful}');

//     if (duration1.inMilliseconds > 0 && duration2.inMilliseconds > 0) {
//       final improvement =
//           ((duration1.inMilliseconds - duration2.inMilliseconds) /
//               duration1.inMilliseconds *
//               100);
//       print('📊 [Test] Speed improvement: ${improvement.toStringAsFixed(1)}%');

//       if (duration2.inMilliseconds < 10) {
//         print(
//             '✅ [Test] CACHE IS WORKING PERFECTLY! Second request was instant (<10ms).');
//       } else if (duration2.inMilliseconds < duration1.inMilliseconds / 3) {
//         print(
//             '✅ [Test] Cache is working! Second request was significantly faster.');
//       } else if (duration2.inMilliseconds < duration1.inMilliseconds / 2) {
//         print('🟡 [Test] Cache might be working, but improvement is small.');
//       } else {
//         print(
//             '❌ [Test] Cache is NOT working. Both requests took similar time.');
//       }

//       // Show cache stats
//       final stats = SimpleCache.instance.getStats();
//       print('� [Test] Cache stats: $stats');
//     } else {
//       print(
//           '⚠️ [Test] Unable to calculate speed improvement due to timing issues');
//     }

//     print('🧪 [ApiManager] ======= CACHE TEST END =======');
//   }

//   /// Create ApiResponse from Dio response
//   ApiResponse _createApiResponse(Response response) {
//     // Check multiple cache indicators
//     final cacheResponse = response.extra['dio_cache_response'];
//     final cacheKey = response.extra['dio_cache_key'];
//     final isFromCache = cacheResponse != null || cacheKey != null;

//     print('� [ApiManager] Cache response: $cacheResponse');
//     print('🔍 [ApiManager] Cache key: $cacheKey');
//     print('🔍 [ApiManager] Is from cache: $isFromCache');
//     print('🔍 [ApiManager] All extras: ${response.extra}');

//     return ApiResponse(
//       statusCode: response.statusCode ?? 200,
//       headers: response.headers.map
//           .map((key, value) => MapEntry(key, value.join(', '))),
//       body: response.data is String ? response.data : jsonEncode(response.data),
//       isSuccessful: response.statusCode != null &&
//           response.statusCode! >= 200 &&
//           response.statusCode! < 300,
//       data: response.data,
//     );
//   }
// }
