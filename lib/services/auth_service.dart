import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../constants/api_constants.dart';
import 'Session/device_token_service.dart';

class AuthService {
  static final AuthService instance = AuthService._();
  AuthService._();

  // Google authentication API call
  Future<AuthApiResponse> authenticateAPI({
    required String email,
    required String displayName,
    required String googleId,
    String? photoUrl,
  }) async {
    try {
      // Get device token for push notifications
      // debugPrint('🔔 [AuthService] Getting device token for login...');
      // DeviceTokenService.instance.debugTokenStatus();
      final deviceToken = await DeviceTokenService.instance.getDeviceToken();
      // debugPrint(
      // '🔔 [AuthService] Device token retrieved: ${deviceToken != null ? "✅ Token available (${deviceToken.length} chars)" : "❌ No token"}');

      final requestBody = {
        ApiConstants.emailKey: email,
        ApiConstants.nameKey: displayName,
        ApiConstants.googleIdKey: googleId,
      };
      if (deviceToken != null) {
        requestBody['device_token'] = deviceToken;
        debugPrint('🔔 [AuthService] Device token added to login request');
      } else {
        debugPrint(
            '⚠️ [AuthService] No device token available for login request');
      }

      debugPrint(
          '📤 [AuthService] Login request body: ${jsonEncode(requestBody)}');
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.googleAuthEndpoint}'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        // Validate required fields in success response
        if (data.containsKey(ApiConstants.userKey)) {
          debugPrint('✅ API authentication successful');
          return AuthApiResponse(
            success: true,
            statusCode: response.statusCode,
            data: data,
            message: data[ApiConstants.messageKey] ?? 'Login successful',
            user: data[ApiConstants.userKey],
          );
        } else {
          return AuthApiResponse(
            success: false,
            statusCode: response.statusCode,
            data: data,
            message: ApiConstants.errorMessage,
          );
        }
      } else {
        // Handle error responses
        final errorMessage = data[ApiConstants.errorKey] ??
            data[ApiConstants.messageKey] ??
            ApiConstants.errorMessage;
        debugPrint('❌ API authentication failed: $errorMessage');
        return AuthApiResponse(
          success: false,
          statusCode: response.statusCode,
          data: data,
          message: errorMessage,
        );
      }
    } catch (error) {
      debugPrint('❌ API Error: $error');
      return AuthApiResponse(
        success: false,
        statusCode: 0,
        data: null,
        message: ApiConstants.errorMessage,
      );
    }
  }

  // Apple authentication API call
  Future<AuthApiResponse> authenticateWithAppleAPI({
    required String appleUserId,
    String? email,
    String? displayName,
  }) async {
    try {
      final deviceToken = await DeviceTokenService.instance.getDeviceToken();

      final requestBody = {
        'apple_user_id': appleUserId,
        'name': displayName ?? 'Apple User',
      };

      // Only include email if provided
      if (email != null && email.isNotEmpty) {
        requestBody[ApiConstants.emailKey] = email;
      }

      if (deviceToken != null) {
        requestBody['device_token'] = deviceToken;
      }

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.appleAuthEndpoint}'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final userData = data[ApiConstants.userKey] as Map<String, dynamic>?;
      final requiresEmailVerification =
          data['requires_email_verification'] == true;
      final appleIdFromResponse =
          userData != null ? userData['apple_user_id'] as String? : null;
      final displayNameFromResponse =
          userData != null ? userData['name'] as String? : displayName;

      if (response.statusCode == 200) {
        if (userData != null) {
          return AuthApiResponse(
            success: true,
            statusCode: response.statusCode,
            data: data,
            message: data[ApiConstants.messageKey] ?? 'Login successful',
            user: userData,
            requiresEmailVerification: requiresEmailVerification,
            appleUserId: appleIdFromResponse ?? appleUserId,
            displayName: displayNameFromResponse ?? 'Apple User',
          );
        } else {
          return AuthApiResponse(
            success: false,
            statusCode: response.statusCode,
            data: data,
            message: ApiConstants.errorMessage,
          );
        }
      } else {
        final errorMessage = data[ApiConstants.errorKey] ??
            data[ApiConstants.messageKey] ??
            ApiConstants.errorMessage;
        return AuthApiResponse(
          success: false,
          statusCode: response.statusCode,
          data: data,
          message: errorMessage,
          appleUserId: appleUserId,
          displayName: displayName,
        );
      }
    } catch (error) {
      return AuthApiResponse(
        success: false,
        statusCode: 0,
        data: null,
        message: ApiConstants.errorMessage,
        appleUserId: appleUserId,
        displayName: displayName,
      );
    }
  }

  // Send OTP for email verification
  Future<AuthApiResponse> sendEmailVerificationOTP(String email) async {
    try {
      final response = await http.post(
        Uri.parse(
            '${ApiConstants.baseUrl}${ApiConstants.sendVerificationOtpEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        return AuthApiResponse(
          success: true,
          statusCode: response.statusCode,
          data: data,
          message: data['message'] ?? 'Verification code sent',
        );
      } else {
        return AuthApiResponse(
          success: false,
          statusCode: response.statusCode,
          data: data,
          message: data['error'] ?? data['message'] ?? 'Failed to send code',
        );
      }
    } catch (error) {
      debugPrint('❌ Send OTP Error: $error');
      return AuthApiResponse(
        success: false,
        statusCode: 0,
        data: null,
        message: 'Failed to send verification code',
      );
    }
  }

  // Verify email OTP and complete Apple Sign-In
  Future<AuthApiResponse> verifyEmailAndCompleteAppleSignIn({
    required String email,
    required String otp,
    String? appleUserId,
    String? displayName,
  }) async {
    try {
      final deviceToken = await DeviceTokenService.instance.getDeviceToken();

      final requestBody = {
        'email': email,
        'otp': otp,
        'apple_user_id': appleUserId,
        'name': displayName ?? 'Apple User',
      };

      if (deviceToken != null) {
        requestBody['device_token'] = deviceToken;
      }

      final response = await http.post(
        Uri.parse(
            '${ApiConstants.baseUrl}${ApiConstants.verifyEmailAppleEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final userData = data[ApiConstants.userKey] as Map<String, dynamic>?;

      if (response.statusCode == 200) {
        if (userData != null) {
          debugPrint('✅ Email verified and Apple sign-in completed');
          return AuthApiResponse(
            success: true,
            statusCode: response.statusCode,
            data: data,
            message: data[ApiConstants.messageKey] ?? 'Verification successful',
            user: userData,
            appleUserId: appleUserId,
            displayName: displayName,
          );
        } else {
          return AuthApiResponse(
            success: false,
            statusCode: response.statusCode,
            data: data,
            message: ApiConstants.errorMessage,
            appleUserId: appleUserId,
            displayName: displayName,
          );
        }
      } else {
        return AuthApiResponse(
          success: false,
          statusCode: response.statusCode,
          data: data,
          message: data['error'] ?? data['message'] ?? 'Verification failed',
          appleUserId: appleUserId,
          displayName: displayName,
        );
      }
    } catch (error) {
      debugPrint('❌ Verify Email Error: $error');
      return AuthApiResponse(
        success: false,
        statusCode: 0,
        data: null,
        message: 'Verification failed',
        appleUserId: appleUserId,
        displayName: displayName,
      );
    }
  }
}

class AuthApiResponse {
  final bool success;
  final int statusCode;
  final Map<String, dynamic>? data;
  final String message;
  final Map<String, dynamic>? user;
  final bool requiresEmailVerification;
  final String? appleUserId;
  final String? displayName;

  AuthApiResponse({
    required this.success,
    this.statusCode = 0,
    required this.data,
    required this.message,
    this.user,
    this.requiresEmailVerification = false,
    this.appleUserId,
    this.displayName,
  });

  // Helper methods to extract specific data
  String? get token => user?[ApiConstants.authTokenKey];
  bool? get isOnboardingDone => user?[ApiConstants.isOnboardingDoneKey];
}
