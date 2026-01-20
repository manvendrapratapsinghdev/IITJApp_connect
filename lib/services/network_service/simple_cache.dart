import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// Simple, reliable cache implementation
class SimpleCache {
  static final SimpleCache _instance = SimpleCache._internal();
  static SimpleCache get instance => _instance;

  SimpleCache._internal();

  final Map<String, CacheEntry> _cache = {};
  final Duration _defaultTtl = Duration(hours: 1);

  /// Store data in cache
  void store(String key, dynamic data, {Duration? ttl}) {
    final entry = CacheEntry(
      data: data,
      timestamp: DateTime.now(),
      ttl: ttl ?? _defaultTtl,
    );
    _cache[key] = entry;
  }

  /// Retrieve data from cache
  T? get<T>(String key) {
    final entry = _cache[key];
    if (entry == null) {
      return null;
    }

    if (entry.isExpired) {
      _cache.remove(key);
      return null;
    }

    return entry.data as T?;
  }

  /// Generate cache key from URL and parameters
  String generateKey(String method, String url, Map<String, dynamic>? params) {
    final paramString = params?.toString() ?? '';
    final combined = '$method-$url-$paramString';
    final bytes = utf8.encode(combined);
    final digest = sha256.convert(bytes);
    return digest.toString().substring(0, 16); // Short hash
  }

  /// Initialize cache and cleanup expired entries (call on app start)
  void initializeAndCleanup() {
    cleanupExpiredEntries();
    debugPrint(
        '🧹 [SimpleCache] Cache initialized and cleaned up on app start');
  }

  /// Clear all cache
  void clear() {
    _cache.clear();
  }

  /// Remove expired entries from cache (call on app lifecycle events)
  void cleanupExpiredEntries() {
    final keysToRemove = <String>[];

    for (final entry in _cache.entries) {
      if (entry.value.isExpired) {
        keysToRemove.add(entry.key);
      }
    }

    for (final key in keysToRemove) {
      _cache.remove(key);
    }

    if (keysToRemove.isNotEmpty) {
      print(
          '🧹 [SimpleCache] Cleaned up ${keysToRemove.length} expired entries');
    }
  }

  /// Get cache stats
  Map<String, dynamic> getStats() {
    int validEntries = 0;
    int expiredEntries = 0;

    for (final entry in _cache.values) {
      if (entry.isExpired) {
        expiredEntries++;
      } else {
        validEntries++;
      }
    }

    return {
      'total_entries': _cache.length,
      'valid_entries': validEntries,
      'expired_entries': expiredEntries,
    };
  }
}

class CacheEntry {
  final dynamic data;
  final DateTime timestamp;
  final Duration ttl;

  CacheEntry({
    required this.data,
    required this.timestamp,
    required this.ttl,
  });

  bool get isExpired => DateTime.now().difference(timestamp) > ttl;
}
