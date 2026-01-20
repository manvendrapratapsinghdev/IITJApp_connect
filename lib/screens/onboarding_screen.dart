import 'package:flutter/material.dart';
import '../constants/theme.dart';
import 'basic_info_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get user data passed from login screen
    final userData =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    // Redirect to the new BasicInfoScreen with user data
    // Wrapped in themed scaffold for consistency
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BasicInfoScreen(userData: userData),
      ),
    );
  }
}
