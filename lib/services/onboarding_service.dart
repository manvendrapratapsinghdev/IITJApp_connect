import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../constants/api_constants.dart';
import '../models/user_profile.dart';
import 'Session/device_token_service.dart';

class OnboardingService {
  final DeviceTokenService _deviceTokenService = DeviceTokenService.instance;

  Future<OnboardingResponse> completeOnboarding({
    required String token,
    required UserProfile userProfile,
  }) async {
    try {
      final deviceToken = await _deviceTokenService.getDeviceToken();
      final requestBody = userProfile.toJson();

      // Debug log: print request body before sending
      debugPrint('[Onboarding] Request Body: ${jsonEncode(requestBody)}');

      // Add device token if available
      if (deviceToken != null) {
        requestBody['device_token'] = deviceToken;
        debugPrint('[Onboarding] Device Token added: $deviceToken');
      }

      debugPrint(
          '[Onboarding] Sending POST to: ${ApiConstants.onboardingCompleteEndpoint}');
      debugPrint(
          '[Onboarding] Headers: Content-Type: application/json, Authorization: Bearer $token');

      final response = await http.post(
        Uri.parse(ApiConstants.onboardingCompleteEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'User-Agent': 'PostmanRuntime/7.32.0',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('[Onboarding] Response Status: ${response.statusCode}');
      debugPrint('[Onboarding] Response Body: ${response.body}');

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && data['success'] == true) {
        final user = data[ApiConstants.userKey];
        debugPrint('[Onboarding] Success: User Data: $user');
        if (user != null && user[ApiConstants.authTokenKey] != null) {
          return OnboardingResponse(
            success: true,
            message: data[ApiConstants.messageKey] ??
                'Onboarding completed successfully',
            user: user,
          );
        } else {
          debugPrint(
              '[Onboarding] Error: Invalid user data received from server.');
          return OnboardingResponse(
            success: false,
            message: 'Invalid user data received from server.',
          );
        }
      } else {
        final errorMessage = data[ApiConstants.errorKey] ??
            data[ApiConstants.messageKey] ??
            ApiConstants.errorMessage;
        debugPrint('[Onboarding] Error: $errorMessage');
        return OnboardingResponse(
          success: false,
          message: errorMessage,
        );
      }
    } catch (error) {
      debugPrint('[Onboarding] Exception: $error');
      return OnboardingResponse(
        success: false,
        message: ApiConstants.errorMessage,
      );
    }
  }
}

class OnboardingResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? user;

  OnboardingResponse({
    required this.success,
    required this.message,
    this.user,
  });
}
