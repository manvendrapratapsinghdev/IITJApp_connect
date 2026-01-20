import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:student/constants/api_constants.dart';
import '../services/auth_service.dart';
import '../services/Session/session_manager.dart';

class LoginController {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'profile',
    ],
  );
  final AuthService _authService = AuthService.instance;

  // Apple authentication flow: Apple Sign-In + API Call
  Future<AuthApiResponse> authenticateWithApple() async {
    try {
      // Step 1: Apple Sign-In
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      ).timeout(
        const Duration(seconds: 120),
        onTimeout: () {
          throw Exception(
              'Apple Sign-In timed out. Please check your internet connection and try again.');
        },
      );

      if (credential.userIdentifier == null) {
        return _createErrorResponse('Apple Sign-In failed.');
      }

      // Get user name from credential
      String? displayName;
      if (credential.givenName != null || credential.familyName != null) {
        displayName =
            '${credential.givenName ?? ''} ${credential.familyName ?? ''}'
                .trim();
        if (displayName.isEmpty) displayName = null;
      }

      // Step 2: Call API with Apple user data - pass everything as-is
      final apiResponse = await _authService
          .authenticateWithAppleAPI(
        appleUserId: credential.userIdentifier!,
        email: credential.email,
        displayName: displayName,
      )
          .timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception(
              'API call timed out. Please check your connection and try again.');
        },
      );

      if (apiResponse.success) {
        if (apiResponse.isOnboardingDone == true) {
          await SessionManager.instance.saveSession(
            userData: apiResponse.user ?? {},
          );
        }
      }

      return apiResponse;
    } catch (error) {
      return _createErrorResponse(error.toString());
    }
  }
  
  // Google authentication flow: Google Sign-In + API Call
  Future<AuthApiResponse> authenticateWithGoogle() async {
    try {
      // Step 1: Google Sign-In with timeout
      final GoogleSignInAccount? googleUser =
          await _googleSignIn.signIn().timeout(
        const Duration(seconds: 120),
        onTimeout: () {
          throw Exception(
              'Google Sign-In timed out. Please check your internet connection and try again.');
        },
      );

      if (googleUser == null) {
        return _createErrorResponse('Google Sign-In was cancelled.');
      }

      // Step 2: Call API with Google user data
      final apiResponse = await _authService
          .authenticateAPI(
        email: googleUser.email,
        displayName: googleUser.displayName ?? 'Unknown User',
        googleId: googleUser.id,
      )
          .timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception(
              'API call timed out. Please check your connection and try again.');
        },
      );

      if (apiResponse.success) {
        if (apiResponse.isOnboardingDone == true) {
          await SessionManager.instance.saveSession(
            userData: apiResponse.user ?? {},
          );
        }

        return apiResponse;
      } else {
        return await _signOutAndReturnError(apiResponse.message);
      }
    } catch (error) {
      return await _signOutAndReturnError();
    }
  }

  // Private method to handle Google sign out with cleanup
  Future<AuthApiResponse> _signOutAndReturnError([String? message]) async {
    try {
      await _googleSignIn.signOut();
    } catch (cleanupError) {
      // Ignore cleanup errors
    }
    return _createErrorResponse(message);
  }

  // Private method to create error response
  AuthApiResponse _createErrorResponse([String? message]) {
    return AuthApiResponse(
      success: false,
      message: message ?? ApiConstants.errorMessage,
      data: null,
      statusCode: 0,
    );
  }
}
