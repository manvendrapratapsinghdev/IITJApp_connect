import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:student/constants/api_constants.dart';
import 'package:student/services/network_service/network_checker.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/apple_sign_in_button.dart';
import '../controllers/login_controller.dart';
import '../constants/theme.dart';
import '../constants/spacing.dart';
import 'landing_screen.dart';
import 'email_verification_screen.dart';
import '../services/analytics_service.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginScreen extends StatefulWidget {
  LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LoginController _loginController = LoginController();
  final AnalyticsService _analyticsService = AnalyticsService();
  bool _isLoading = false;

  Future<void> _handleAppleSignIn(BuildContext context) async {
    setState(() {
      _isLoading = true;
    });
    bool isConnected = await NetworkChecker.checkConnection(context);
    if (!isConnected) {
      setState(() {
        _isLoading = false;
      });
      return;
    }
    try {
      final result = await _loginController.authenticateWithApple();

      if (mounted) {
        if (result.success) {
          if (result.requiresEmailVerification) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EmailVerificationScreen(
                  appleUserId: result.appleUserId,
                  appleDisplayName: result.displayName,
                  tempUserData: result.user ?? result.data,
                ),
              ),
            );
            return;
          }
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result.message,
                style: TextStyle(color: AppColors.text),
              ),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 3),
            ),
          );
          final isOnboardingDone = result.isOnboardingDone ?? false;

          if (isOnboardingDone == true) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => LandingScreen(),
                settings: const RouteSettings(name: '/landing'),
              ),
            );
          } else {
            Navigator.pushReplacementNamed(
              context,
              '/onboarding',
              arguments: result.user,
            );
          }
        } else if (result.message == 'EMAIL_VERIFICATION_REQUIRED') {
          final appleUserId = result.appleUserId ?? result.data?['apple_user_id'];
          final appleDisplayName =
              result.displayName ?? result.data?['display_name'];
          // Navigate to email verification screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EmailVerificationScreen(
                appleUserId: appleUserId,
                appleDisplayName: appleDisplayName,
                tempUserData: result.user ?? result.data,
              ),
            ),
          );
        } else {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '❌ ${result.message}',
                style: TextStyle(color: AppColors.text),
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ApiConstants.errorMessage,
              style: TextStyle(color: AppColors.text),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleGoogleSignIn(BuildContext context) async {
    setState(() {
      _isLoading = true;
    });
    bool isConnected = await NetworkChecker.checkConnection(context);
    if (!isConnected) return; // Stop further execution if no network
    try {
      final result = await _loginController.authenticateWithGoogle();

      if (mounted) {
        if (result.success) {
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result.message,
                style: TextStyle(color: AppColors.text),
              ),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 3),
            ),
          );
          final isOnboardingDone = result.isOnboardingDone ?? false;

          if (isOnboardingDone == true) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => LandingScreen(),
                settings: const RouteSettings(name: '/landing'),
              ),
            );
          } else {
            Navigator.pushReplacementNamed(
              context,
              '/onboarding',
              arguments: result
                  .user, // Pass properly structured user data to onboarding
            );
          }
        } else {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '❌ ${result.message}',
                style: TextStyle(color: AppColors.text),
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ApiConstants.errorMessage,
              style: TextStyle(color: AppColors.text),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.cardToScreenPadding),
                child: Card(
                  color: AppColors.card,
                  elevation: AppSpacing.cardElevation,
                  shadowColor: AppColors.text.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppSpacing.cardBorderRadius),
                    side: BorderSide(
                      color: AppColors.accent,
                      width: 1,
                    ),
                  ),
                  child: Container(
                    constraints: const BoxConstraints(
                        maxWidth: 480), // Added max width for large screens
                    padding: const EdgeInsets.all(
                        AppSpacing.cardInternalPadding * 1.6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'AIGyan Connect',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                            color: AppColors.text,
                            fontFamily: AppFontFamilies.robotoBold,
                          ),
                        ),
                        const SizedBox(
                            height: AppSpacing.relatedElementSpacing * 4),
                        Text(
                          'Welcome to the Network & Collaboration App',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.3,
                            color: AppColors.description,
                            fontFamily: AppFontFamilies.robotoMedium,
                          ),
                        ),
                        const SizedBox(
                            height: AppSpacing.formElementSpacing * 1.67),
                        Container(
                          color: AppColors.card,
                          child: SizedBox(
                            width: double.infinity, // Make button full width
                            child: _isLoading
                                ? Center(
                                    child: SizedBox(
                                      height: AppSpacing.buttonHeight,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                            strokeWidth: 3,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    AppColors.text)),
                                      ),
                                    ),
                                  )
                                : Column(
                                    children: [
                                      GoogleSignInButton(
                                        onPressed: () {
                                          _analyticsService
                                              .logClick('google_sign_in');
                                          _handleGoogleSignIn(context);
                                        },
                                      ),
                                      if (Platform.isIOS) ...[
                                        const SizedBox(
                                            height: AppSpacing
                                                    .relatedElementSpacing *
                                                4),
                                        AppleSignInButton(
                                          onPressed: () {
                                            _analyticsService
                                                .logClick('apple_sign_in');
                                            _handleAppleSignIn(context);
                                          },
                                        ),
                                      ],
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(
                            height: AppSpacing.relatedElementSpacing * 8),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.lightAccent,
                              fontFamily: AppFontFamilies.robotoRegular,
                            ),
                            children: [
                              TextSpan(
                                text: 'Note: ',
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.priorityRed,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(
                                text: 'This app is exclusively for Executive M.Tech batch of IIT Jodhpur',
                                style: AppTextStyles.body.copyWith( color: AppColors.text),
                              ),
                            ],
                          ),
                        ),
                        
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 40.0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pushNamed('/privacy-policy');
                        },
                        child: Text(
                          'Privacy Policy',
                          style: TextStyle(
                            color: AppColors.linkColor,
                            decoration: TextDecoration.underline,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(width: 24),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pushNamed('/terms-conditions');
                        },
                        child: Text(
                          'Terms and Conditions',
                          style: TextStyle(
                            color: AppColors.linkColor,
                            decoration: TextDecoration.underline,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.description,
                        fontFamily: AppFontFamilies.robotoRegular,
                      ),
                      children: [
                        const TextSpan(text: 'Made with ❤️ from '),
                        WidgetSpan(
                          child: GestureDetector(
                            onTap: () async {
                              final Uri url = Uri.parse(
                                  'https://www.linkedin.com/in/manvendrapratapsinghdev/');
                              try {
                                // Use platformDefault which works better in emulators
                                bool launched = await launchUrl(
                                  url,
                                  mode: LaunchMode.platformDefault,
                                );
                                if (!launched) {
                                  // If platform default fails, try external application
                                  await launchUrl(
                                    url,
                                    mode: LaunchMode.externalApplication,
                                  );
                                }
                              } catch (e) {
                                print('Could not launch LinkedIn URL: $e');
                                // Show a user-friendly message
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Unable to open LinkedIn profile'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                              }
                            },
                            child: Text('Manvendra', style: AppTextStyles.link),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
