import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student/constants/api_constants.dart';

class SessionManager {
  static SessionManager? _instance;
  static SessionManager get instance => _instance ??= SessionManager._();
  SessionManager._();

  // Keys for SharedPreferences
  static const String _userDataKey = 'user_data';
  static const String _themePreferenceKey = 'theme_preference';
  static const String _deviceTokenLastUpdateKey =
      'device_authToken_last_update_time';

  // Single SharedPreferences instance
  SharedPreferences? _prefs;

  Map<String, dynamic>? _userData;
  bool? _isLogin;
  String? _themePreference;

  Future<void> initialize() async {
    debugPrint('🔧 Initializing SessionManager...');
    try {
      _prefs = await SharedPreferences.getInstance();
      debugPrint('✅ SharedPreferences instance initialized');
      await fetchSession();
      await _loadThemePreference();
    } catch (error) {
      debugPrint('❌ Error initializing SessionManager: $error');
    }
  }

  /// Ensures SharedPreferences is available, initializes if needed
  Future<SharedPreferences> _getPrefs() async {
    if (_prefs == null) {
      debugPrint(
          '⚠️ SharedPreferences not initialized, creating new instance...');
      _prefs = await SharedPreferences.getInstance();
    }
    return _prefs!;
  }

  bool get isLogin => _isLogin ?? false;

  Map<String, dynamic>? get userData => _userData;

  Future<void> handleExpiredAuthError() async {
    debugPrint('🚨 Authentication expired detected');
    await clearSession();
    // Logout user and navigate to login screen
  }

  // Save user session
  Future<void> saveSession({
    required Map<String, dynamic> userData,
    bool isupdate = false,
  }) async {
    try {
      final prefs = await _getPrefs();
      _userData = userData;
      _isLogin = true;
      await prefs.setString(
          ApiConstants.authTokenKey, userData[ApiConstants.authTokenKey] ?? '');
      await prefs.setString(_userDataKey, jsonEncode(userData));
      await prefs.reload();
      await fetchSession();
    } catch (error) {
      debugPrint('❌ Error saving session: $error');
    }
  }

  // Get current session
  Future<void> fetchSession() async {
    debugPrint('🟡 [SessionManager] fetchSession() started');
    try {
      debugPrint('🟡 [SessionManager] Getting SharedPreferences instance...');
      final prefs = await _getPrefs();
      debugPrint('🟢 [SessionManager] SharedPreferences instance acquired');
      final tempToken = prefs.getString(ApiConstants.authTokenKey);
      final userDataString = prefs.getString(_userDataKey);
      debugPrint('🟡 [SessionManager] Raw userData string: $userDataString');
      if (tempToken == null || userDataString == null) {
        debugPrint('❌ [SessionManager] No session data found');
        _isLogin = false;
        return;
      }
      try {
        _userData = jsonDecode(userDataString) as Map<String, dynamic>;
        debugPrint('🟢 [SessionManager] userData decoded: $_userData');
      } catch (jsonError) {
        debugPrint('❌ [SessionManager] Error decoding: $jsonError');
        _userData = null;
        _isLogin = false;
        return;
      }
      _isLogin = true;
    } catch (error) {
      debugPrint('❌ [SessionManager] Error getting session: $error');
      _isLogin = false;
    }
    debugPrint('🔵 [SessionManager] fetchSession() finished');
  }

  Future<void> clearSession() async {
    try {
      final prefs = await _getPrefs();
      await prefs.remove(ApiConstants.authTokenKey);
      await prefs.remove(_userDataKey);
      await prefs
          .remove(_deviceTokenLastUpdateKey); // Clear device token timestamp
      debugPrint('🗑️ Session cleared successfully');
    } catch (error) {
      debugPrint('❌ Error clearing session: $error');
    }
    _userData = null;
    _isLogin = false;
  }

  String? get authToken {
    final token = userData?[ApiConstants.authTokenKey];
    return token?.toString();
  }

  /// Returns the userId as a String, or null if not present
  String? get userId {
    final id = userData?['user_id'] ?? userData?['id'];
    return id?.toString();
  }

  /// Returns the role as a String, or null if not present
  String? get role {
    final r = userData?['role'];
    return r?.toString();
  }

  /// Returns the userId as a String, or null if not present
  String? get deviceToken {
    final deviceToken = userData?['device_token'];
    return deviceToken?.toString();
  }

  // Theme preference methods
  Future<String> getThemeMode() async {
    try {
      final prefs = await _getPrefs();
      _themePreference = prefs.getString(_themePreferenceKey) ?? 'auto';
      debugPrint('🎨 Theme preference loaded: $_themePreference');
      return _themePreference!;
    } catch (error) {
      debugPrint('❌ Error loading theme preference: $error');
      _themePreference = 'auto';
      return 'auto';
    }
  }

  Future<void> setThemeMode(String theme) async {
    try {
      final prefs = await _getPrefs();
      _themePreference = theme;
      await prefs.setString(_themePreferenceKey, theme);
      debugPrint('✅ Theme preference saved: $theme');
    } catch (error) {
      debugPrint('❌ Error saving theme preference: $error');
    }
  }

  Future<void> _loadThemePreference() async {
    _themePreference = await getThemeMode();
  }

  /// Save the device token last update timestamp
  Future<void> saveDeviceTokenLastUpdateTime(int timestamp) async {
    try {
      final prefs = await _getPrefs();
      await prefs.setInt(_deviceTokenLastUpdateKey, timestamp);
      debugPrint('✅ Device token last update time saved: $timestamp');
    } catch (error) {
      debugPrint('❌ Error saving device token last update time: $error');
    }
  }

  /// Check if device token should be updated (based on time interval)
  Future<bool> shouldUpdateDeviceToken() async {
    final lastUpdateMillis = await getDeviceTokenLastUpdateTime();
    if (lastUpdateMillis == null) {
      return true; // First time, should update
    }

    final lastUpdate = DateTime.fromMillisecondsSinceEpoch(lastUpdateMillis);
    final now = DateTime.now();
    final difference = now.difference(lastUpdate);

    return difference.inDays >= 1;
  }

  // Device Token Management Methods
  /// Get the last device token update timestamp
  Future<int?> getDeviceTokenLastUpdateTime() async {
    try {
      final prefs = await _getPrefs();
      return prefs.getInt(_deviceTokenLastUpdateKey);
    } catch (error) {
      debugPrint('❌ Error getting device token last update time: $error');
      return null;
    }
  }
}
