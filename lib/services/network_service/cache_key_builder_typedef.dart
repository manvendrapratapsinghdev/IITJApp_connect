// This file documents the CacheKeyBuilder typedef for dio_cache_interceptor v4.x
// Source: https://pub.dev/documentation/dio_cache_interceptor/4.0.5/dio_cache_interceptor/CacheKeyBuilder.html

import 'package:dio/dio.dart';

/// Signature for custom cache key builder functions used by dio_cache_interceptor.
///
/// Example from dio_cache_interceptor:
/// ```dart
/// typedef CacheKeyBuilder = String Function(RequestOptions request, {required String method});
/// ```
///
/// Your custom function must match this signature exactly.
typedef CacheKeyBuilder = String Function(RequestOptions request,
    {required String method});
