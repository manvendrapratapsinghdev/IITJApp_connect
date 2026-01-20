import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

class ApiCacheConfigs {
  /// Clear all cache entries in the shared cache store
  static Future<void> clearAllCache() async {
    await _cacheStore.clean();
  }

  static final _cacheStore =
      MemCacheStore(maxSize: 50 * 1024 * 1024); // 50MB, no maxEntrySize

  /// Expose cache store for direct access
  static MemCacheStore get cacheStore => _cacheStore;

  /// Custom cache key builder that ignores Authorization header
  static String customCacheKeyBuilder(RequestOptions request,
      {required String method}) {
    // Create a copy of headers without Authorization for cache key generation
    final headersForKey = Map<String, dynamic>.from(request.headers);
    headersForKey.remove('Authorization');

    final uri = request.uri.toString();
    final method = request.method;

    // Generate key based on method, URI, and headers (without Authorization)
    final keyString = '$method-$uri-${headersForKey.toString()}';
    print('🔑 [Cache] Generated cache key: ${keyString.hashCode}');

    return keyString;
  }

  /// Returns a CacheOptions instance with given duration and policy
  static CacheOptions build({
    required CachePolicy policy,
    Duration? maxStale,
    // List<int> hitCacheOnErrorExcept = const [401, 403, 422],
    CachePriority priority = CachePriority.normal,
    bool allowPostMethod = false,
    bool useCustomKeyBuilder = true,
  }) {
    return CacheOptions(
      store: _cacheStore,
      policy: policy,
      maxStale: maxStale,
      priority: priority,
      cipher: null,
      // If the custom builder's signature mismatches the package's typedef, fall back gracefully
      // Temporarily disable custom key builder due to signature mismatch; use default implementation
      keyBuilder: CacheOptions.defaultCacheKeyBuilder,
      allowPostMethod: allowPostMethod,
    );
  }

  static final CacheOptions shortTerm = build(
    policy: CachePolicy.request,
    maxStale: const Duration(minutes: 5),
  );

  static final CacheOptions mediumTerm = build(
    policy: CachePolicy.request,
    maxStale: const Duration(hours: 1),
  );

  static final CacheOptions longTerm = build(
    policy: CachePolicy.request,
    maxStale: const Duration(days: 1),
  );
  static final CacheOptions oneTimer = build(
    policy: CachePolicy.request,
    maxStale: const Duration(days: 10),
  );
  static final CacheOptions shortTermForce = build(
    policy: CachePolicy.refreshForceCache,
    maxStale: const Duration(minutes: 5),
  );

  static final CacheOptions mediumTermForce = build(
    policy: CachePolicy.refreshForceCache,
    maxStale: const Duration(hours: 1),
  );

  static final CacheOptions longTermForce = build(
    policy: CachePolicy.refreshForceCache,
    maxStale: const Duration(days: 1),
  );
  static final CacheOptions oneTimerForce = build(
    policy: CachePolicy.refreshForceCache,
    maxStale: const Duration(days: 10),
  );
  static final CacheOptions noCache = build(
    policy: CachePolicy.noCache,
  );
}
