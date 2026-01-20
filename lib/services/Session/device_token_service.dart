import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:student/services/Session/session_manager.dart';
import 'package:student/services/firebase_messaging_service.dart';
import '../network_service/dio_api_client.dart';

class DeviceTokenService {
  static DeviceTokenService? _instance;
  static DeviceTokenService get instance =>
      _instance ??= DeviceTokenService._();
  DeviceTokenService._();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  String? _currentToken;

  String? get currentToken => _currentToken;

  /// Check if service is initialized and has a token
  bool get hasToken => _currentToken != null;

  /// Initialize Firebase Messaging
  Future<void> initialize() async {
    try {
      debugPrint('🔔 Initializing Firebase Messaging...');

      // Request permission for notifications first
      NotificationSettings settings =
          await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      debugPrint(
          '🔔 Firebase Messaging permission status: ${settings.authorizationStatus}');

      // Listen for token refresh
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        debugPrint('🔄 FCM Token refreshed: $newToken');
        _currentToken = newToken;
        // Only update token on backend if user is logged in
        if (SessionManager.instance.authToken != null) {
          _updateTokenIfNeeded(newToken);
        }
      });

      // Get initial token and cache it (don't update backend yet)
      final token = await _firebaseMessaging.getToken();
      if (token != null) {
        _currentToken = token;
        debugPrint('📱 Initial FCM token cached: ${token.substring(0, 50)}...');
      } else {
        debugPrint('⚠️ Failed to get FCM token - permissions may be denied');
      }

      debugPrint('✅ Firebase Messaging initialized successfully');
    } catch (error) {
      debugPrint('❌ Error initializing Firebase Messaging: $error');
    }
  }

  /// Update token if needed based on time interval
  Future<void> _updateTokenIfNeeded(String newToken) async {
    try {
      _currentToken = newToken;
      String? authToken = SessionManager.instance.authToken;
      if (authToken == null) {
        debugPrint('👤 User not logged in, skipping token update');
        return;
      }
      if (SessionManager.instance.deviceToken == newToken) {
        debugPrint('🔍 Device token unchanged, skipping update');
        return;
      }
      // Use SessionManager to check if update is needed
      bool shouldUpdate =
          await SessionManager.instance.shouldUpdateDeviceToken();

      if (!shouldUpdate) {
        debugPrint(
            '🕒 Skipping token update - last updated less than a day ago');
        return;
      }

      debugPrint('📤 Updating device token on backend...');
      final response = await DioApiClient.instance.put(
        '/api/auth/device-token',
        data: {'device_token': newToken},
      );

      if (response.isSuccessful) {
        // Use SessionManager to save the update timestamp
        await SessionManager.instance.saveDeviceTokenLastUpdateTime(
          DateTime.now().millisecondsSinceEpoch,
        );
        debugPrint('✅ Device token updated successfully');
      }
    } catch (error) {
      debugPrint('❌ Error updating device token: $error');
    }
  }

  /// Update token for logged in user
  Future<void> updateTokenForUser() async {
    if (_currentToken != null) {
      await _updateTokenIfNeeded(_currentToken!);
    } else {
      final token = await _firebaseMessaging.getToken();
      if (token != null) {
        await _updateTokenIfNeeded(token);
      } else {
        // Set background message handler for Firebase Messaging
        FirebaseMessaging.onBackgroundMessage(
            firebaseMessagingBackgroundHandler);

        await initialize();
      }
    }
  }

  /// Get device token (public method)
  Future<String?> getDeviceToken() async {
    // Return cached token if available
    if (_currentToken != null) {
      return _currentToken;
    }

    // Otherwise fetch new token
    return await _refreshDeviceToken();
  }

  Future<String?> _refreshDeviceToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        _currentToken = token;
        debugPrint('📱 COMPLETE DEVICE TOKEN:');
        debugPrint('🔥 $token');
        debugPrint('📱 Token length: ${token.length} characters');
        debugPrint(
            '📱 First 50 chars: ${token.substring(0, token.length > 50 ? 50 : token.length)}...');
        await _updateTokenIfNeeded(token);
        return token;
      } else {
        debugPrint('❌ Failed to get device token');
        return null;
      }
    } catch (error) {
      debugPrint('❌ Error getting device token: $error');
      return null;
    }
  }

  /// Clear cached token (for logout)
  Future<void> clearToken() async {
    _currentToken = null;
    await _firebaseMessaging.deleteToken();
    debugPrint('🗑️ Device token cleared from cache');
  }

  /// Debug method to check current device token status
  void debugTokenStatus() {
    debugPrint('🔍 [DeviceTokenService] Debug Status:');
    debugPrint('🔍 Has cached token: ${_currentToken != null}');
    if (_currentToken != null) {
      debugPrint('🔍 Cached token length: ${_currentToken!.length}');
      debugPrint(
          '🔍 Cached token preview: ${_currentToken!.substring(0, 50)}...');
    }
    debugPrint('🔍 Service initialized: ${hasToken}');
  }
}
