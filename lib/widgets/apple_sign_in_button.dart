import 'package:flutter/material.dart';
import '../constants/theme.dart';
import '../constants/spacing.dart';

class AppleSignInButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;

  const AppleSignInButton({
    super.key,
    required this.onPressed,
    this.text = 'Sign in with Apple',
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    // Dynamically reduce font size for very narrow screens to avoid wrapping.
    final baseFontSize = 20.0;
    final adaptiveFontSize =
        width < 320 ? 16.0 : (width < 360 ? 18.0 : baseFontSize);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.text, // Black/white based on theme
          foregroundColor: AppColors.background,
          padding: EdgeInsets.symmetric(
            vertical: AppSpacing.buttonVerticalPadding + 4,
            horizontal: width < 320
                ? AppSpacing.relatedElementSpacing * 2.5
                : AppSpacing.relatedElementSpacing * 4,
          ),
          textStyle: AppTextStyles.button,
          elevation: 8,
          shadowColor: Colors.black.withValues(alpha: 0.3),
          side: BorderSide(color: AppColors.accent, width: 1.0),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(AppSpacing.buttonBorderRadius * 0.86),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.apple,
              size: 28,
              color: AppColors.background,
            ),
            SizedBox(width: AppSpacing.relatedElementSpacing),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                textAlign: TextAlign.center,
                style: AppTextStyles.button.copyWith(
                  color: AppColors.background,
                  fontSize: adaptiveFontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
