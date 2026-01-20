import 'package:flutter/material.dart';
import 'package:student/utils/utilities.dart';

import '../constants/api_constants.dart';
import '../models/user.dart';
import 'network_service/dio_api_client.dart';
import 'network_service/cache.dart';
import 'Session/session_manager.dart';
import 'auth_service.dart';

class UserService {
  static UserService? _instance;
  static UserService get instance => _instance ??= UserService._();

  UserService._();

  // Get current user profile from API
  Future<UserProfileResponse> getCurrentUserProfile() async {
    try {
      final response = await DioApiClient.instance.get(
        '/api/user/profile',
        cacheOptions:
            ApiCacheConfigs.shortTermForce, // Cache user profile for 1 hour
      );
      if (response.isSuccessful) {
        final data = response.json;
        if (data != null) {
          try {
            final userResponse = UserProfileResponse.fromJson(data);
            if (userResponse.user != null) {
              await SessionManager.instance.saveSession(
                  userData: userResponse.user!.toJson(), isupdate: true);
            }
            return userResponse;
          } catch (parseError) {
            debugPrint('❌ Error parsing user profile data: $parseError');
            return UserProfileResponse(
              success: true, // Still consider API call successful
              message: 'Error parsing user data: $parseError',
            );
          }
        } else {
          debugPrint('❌ Empty or invalid JSON response');
          return UserProfileResponse(
            success: false,
            message: 'Invalid API response format',
          );
        }
      } else {
        print('❌ Failed to fetch user profile: ${response.message}');
        return UserProfileResponse(
          success: false,
          message: response.message,
        );
      }
    } catch (error) {
      print('💥 User profile error: $error');
      return UserProfileResponse(
        success: false,
        message: 'Network error: $error',
      );
    }
  }

  // Update user profile
  Future<UserProfileResponse> updateUserProfile({
    required Map<String, dynamic> profileData,
  }) async {
    try {
      final response = await DioApiClient.instance.put(
        '/api/user/profile',
        data: profileData,
      );
      debugPrint('📊 Update profile response status: ${response.statusCode}');
      if (response.isSuccessful && response.success) {
        final data = response.json!;
        debugPrint('✅ User profile updated successfully');

        final userResponse = UserProfileResponse.fromJson(data);

        // Update cached user data
        if (userResponse.user != null) {
          debugPrint('💾 Updated user data cached');
          await SessionManager.instance.saveSession(
            userData: userResponse.user!.toJson(),
            isupdate: true,
          );
        }

        return userResponse;
      } else {
        debugPrint('❌ Failed to update user profile: ${response.message}');
        return UserProfileResponse(
          success: false,
          message: response.message,
        );
      }
    } catch (error) {
      debugPrint('💥 Update profile error: $error');
      return UserProfileResponse(
        success: false,
        message: 'Network error: $error',
      );
    }
  }

  // Delete user account
  Future<bool> deleteAccount() async {
    try {
      debugPrint('🗑️ Deleting user account');

      final response = await DioApiClient.instance.delete(
        ApiConstants.deleteAccountEndpoint,
      );

      debugPrint('📊 Delete account response status: ${response.statusCode}');

      if (response.isSuccessful && response.success) {
        debugPrint('✅ Account deleted successfully');

        // Clear all local data, cache, and session
        await Utilities.clearAllUserData();

        return true;
      } else {
        await Utilities.clearAllUserData();
        debugPrint('❌ Failed to delete account: ${response.message}');
        return false;
      }
    } catch (error) {
      await Utilities.clearAllUserData();
      debugPrint('💥 Delete account error: $error');
      return false;
    }
  }

  // Logout API call using DioApiClient
  Future<AuthApiResponse> logout() async {
    try {
      debugPrint('🚪 Logging out user');

      final response = await DioApiClient.instance.post(
        '/api/auth/logout',
      );

      debugPrint('📊 Logout response status: ${response.statusCode}');

      if (response.isSuccessful && response.success) {
        final data = response.json ?? {};
        debugPrint('✅ Logout successful');

        // Clear all local data, cache, and session
        await Utilities.clearAllUserData();

        return AuthApiResponse(
          success: true,
          statusCode: response.statusCode,
          data: data,
          message: data[ApiConstants.messageKey] ?? 'Logout successful',
        );
      } else {
        debugPrint('❌ Logout failed: ${response.message}');
        // Even if API logout fails, clear local data for security
        await Utilities.clearAllUserData();
        return AuthApiResponse(
          success: false,
          statusCode: response.statusCode,
          data: response.json,
          message: response.message,
        );
      }
    } catch (error) {
      debugPrint('💥 Logout error: $error');
      // Clear local data even on error for security
      await Utilities.clearAllUserData();
      return AuthApiResponse(
        success: false,
        statusCode: 0,
        data: null,
        message: 'Network error: $error',
      );
    }
  }
}
