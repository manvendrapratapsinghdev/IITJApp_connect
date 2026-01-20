import 'package:flutter/material.dart';
import 'package:student/services/Session/session_manager.dart';
import '../models/user_profile.dart';
import '../services/onboarding_service.dart';

class OnboardingController {
  // List of required fields for onboarding
  static const List<String> requiredFields = [
    'name',
    'email',
    'phone',
    'whatsapp',
    'company',
    'expertise',
    'experience',
  ];

  // Validate required fields before API call
  String? validateRequiredFields() {
    final profile = userProfile;
    if (profile.name.trim().isEmpty) return 'Name is required.';
    if (profile.email.trim().isEmpty) return 'Email is required.';
    if (profile.phone.trim().isEmpty) return 'Phone number is required.';
    if (profile.whatsapp.trim().isEmpty) return 'WhatsApp number is required.';
    if (profile.company.trim().isEmpty) return 'Company is required.';
    if (profile.expertise.trim().isEmpty) return 'Expertise is required.';
    if (profile.experience.trim().isEmpty) return 'Experience is required.';
    return null;
  }

  final OnboardingService _onboardingService = OnboardingService();
  String? _userToken; // Store token for API calls

  UserProfile userProfile = UserProfile(
    name: '',
    email: '',
    mobile: '',
    whatsapp: '',
    age: null,
    company: '',
    expertise: '',
    experience: '',
    registerAsAdmin: false, // Not auto-checked
    phone: '',
    linkedinUrl: '',
    githubUrl: '',
    bio: '',
    interests: '',
  );

  // Set token when controller is initialized
  void setToken(String token) {
    _userToken = token;
  }

  void updateField(String key, dynamic value) {
    switch (key) {
      case 'name':
        userProfile.name = value;
        break;
      case 'email':
        userProfile.email = value;
        break;
      case 'phone':
        userProfile.phone = value;
        break;
      case 'whatsapp':
        userProfile.whatsapp = value;
        break;
      case 'age':
        userProfile.age = value;
        break;
      case 'company':
        userProfile.company = value;
        break;
      case 'expertise':
        userProfile.expertise = value;
        break;
      case 'experience':
        userProfile.experience = value;
        break;
      case 'registerAsAdmin':
        userProfile.registerAsAdmin = value;
        break;
      case 'linkedin_url':
        userProfile.linkedinUrl = value;
        break;
      case 'github_url':
        userProfile.githubUrl = value;
        break;
      case 'bio':
        userProfile.bio = value;
        break;
      case 'interests':
        userProfile.interests = value;
        break;
      case 'admin_request':
        userProfile.registerAsAdmin = value;
      case 'admin_status':
        userProfile.adminStatus = value;
    }
  }

  // Submit profile to backend
  Future<OnboardingResponse> submitProfile() async {
    if (_userToken == null) {
      return OnboardingResponse(
        success: false,
        message: 'User token is missing. Please log in again.',
        user: null,
      );
    }
    debugPrint('Validating required fields...');
    final missingFieldError = validateRequiredFields();
    if (missingFieldError != null) {
      return OnboardingResponse(
        success: false,
        message: missingFieldError,
        user: null,
      );
    }
    debugPrint('Submitting profile: ${userProfile.toJson()}');
    final response = await _onboardingService.completeOnboarding(
      token: _userToken!,
      userProfile: userProfile,
    );
    debugPrint('Onboarding response: ${response.message}');
    // If onboarding successful, complete the session
    if (response.success) {
      await SessionManager.instance.saveSession(userData: response.user!);
    }
    return response;
  }
}
