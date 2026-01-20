import 'package:flutter/material.dart';
import '../constants/theme.dart';
import '../constants/spacing.dart';
import '../constants/api_constants.dart';
import '../services/auth_service.dart';
import '../services/Session/session_manager.dart';
import 'landing_screen.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String? appleUserId;
  final String? appleDisplayName;
  final Map<String, dynamic>? tempUserData;

  const EmailVerificationScreen({
    super.key,
    this.appleUserId,
    this.appleDisplayName,
    this.tempUserData,
  });

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _otpFocusNode = FocusNode();
  final AuthService _authService = AuthService.instance;

  bool _isLoading = false;
  bool _otpSent = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Listen to email changes to reset OTP state
    _emailController.addListener(_onEmailChanged);
  }

  void _onEmailChanged() {
    if (_otpSent && _emailController.text.isNotEmpty) {
      setState(() {
        _otpSent = false;
        _otpController.clear();
        _errorMessage = null;
      });
    }
  }

  @override
  void dispose() {
    _emailController.removeListener(_onEmailChanged);
    _emailController.dispose();
    _otpController.dispose();
    _emailFocusNode.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  Future<void> _sendOTP() async {
    final username = _emailController.text.trim();

    if (username.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your username';
      });
      return;
    }

    // Validate username format (alphanumeric, dots, hyphens, underscores)
    final usernameRegex = RegExp(r'^[\w.-]+$');
    if (!usernameRegex.hasMatch(username)) {
      setState(() {
        _errorMessage = 'Please enter a valid username';
      });
      return;
    }

    // Construct full email with domain
    final email = '$username@iitj.ac.in';

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Call your backend API to send OTP
      // Replace this with actual API call
      final response = await _authService.sendEmailVerificationOTP(email);

      if (response.success) {
        // Close keyboard
        _emailFocusNode.unfocus();
        
        setState(() {
          _otpSent = true;
          _isLoading = false;
        });
        _showSuccessMessage('Verification code sent to $email');
      } else {
        setState(() {
          _errorMessage = response.message;
          _isLoading = false;
        });
      }
    } catch (error) {
      setState(() {
        _errorMessage = 'Failed to send verification code. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _verifyOTP() async {
    final username = _emailController.text.trim();
    final email = '$username@iitj.ac.in';
    final otp = _otpController.text.trim();

    if (otp.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter the verification code';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Verify OTP and complete Apple Sign-In registration
      final response = await _authService.verifyEmailAndCompleteAppleSignIn(
        email: email,
        otp: otp,
        appleUserId: widget.appleUserId,
        displayName: widget.appleDisplayName,
      );

      if (mounted) {
        if (response.success) {
          final isOnboardingDone = response.isOnboardingDone ?? false;

          if (isOnboardingDone) {
            await SessionManager.instance.saveSession(
              userData: response.user ?? {},
            );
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
              arguments: response.user,
            );
          }
        } else {
          setState(() {
            _errorMessage = response.message;
            _isLoading = false;
          });
        }
      }
    } catch (error) {
      setState(() {
        _errorMessage = 'Verification failed. Please try again.';
        _isLoading = false;
      });
    }
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: AppColors.text),
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Verify Email',
          style: TextStyle(color: AppColors.text),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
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
                  constraints: const BoxConstraints(maxWidth: 480),
                  padding: const EdgeInsets.all(
                      AppSpacing.cardInternalPadding * 1.6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'University Email Required',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.relatedElementSpacing * 2),
                      Text(
                        'To access university content, please verify your university email address.',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.description,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.formElementSpacing),
                      TextField(
                        controller: _emailController,
                        focusNode: _emailFocusNode,
                        keyboardType: TextInputType.text,
                        style: TextStyle(color: AppColors.text),
                        decoration: InputDecoration(
                          labelText: 'University Email',
                          hintText: 'your.name',
                          labelStyle: TextStyle(color: AppColors.description),
                          hintStyle: TextStyle(color: AppColors.description.withOpacity(0.5)),
                          suffix: Text(
                            '@iitj.ac.in',
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 16,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.accent),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.accent, width: 2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.accent.withOpacity(0.5)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      if (_otpSent) ...[
                        const SizedBox(height: AppSpacing.formElementSpacing),
                        TextField(
                          controller: _otpController,
                          focusNode: _otpFocusNode,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _verifyOTP(),
                          style: TextStyle(color: AppColors.text),
                          decoration: InputDecoration(
                            labelText: 'Verification Code',
                            hintText: 'Enter 6-digit code',
                            labelStyle: TextStyle(color: AppColors.description),
                            hintStyle: TextStyle(color: AppColors.description.withOpacity(0.5)),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: AppColors.accent),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: AppColors.accent, width: 2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                      if (_errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.relatedElementSpacing),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.error),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: AppColors.error, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: TextStyle(
                                    color: AppColors.error,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.formElementSpacing),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : (_otpSent ? _verifyOTP : _sendOTP),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.background,
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.buttonVerticalPadding + 4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  AppSpacing.buttonBorderRadius * 0.86),
                            ),
                          ),
                          child: _isLoading
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.linkColor),
                                  ),
                                )
                              : Text(
                                  _otpSent ? 'Verify Code' : 'Send Verification Code',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      if (_otpSent) ...[
                        const SizedBox(height: AppSpacing.relatedElementSpacing),
                        Center(
                          child: TextButton(
                            onPressed: _isLoading ? null : _sendOTP,
                            child: Text(
                              'Resend Code',
                              style: TextStyle(
                                color: AppColors.linkColor,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
