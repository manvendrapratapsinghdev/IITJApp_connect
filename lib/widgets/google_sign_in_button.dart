import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/theme.dart';
import '../constants/spacing.dart';

class GoogleSignInButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;

  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    this.text = 'Sign in with Google',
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
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
          padding: EdgeInsets.symmetric(
            vertical: AppSpacing.buttonVerticalPadding + 4,
            // Reduce horizontal padding slightly on very small screens to save space.
            horizontal: width < 320
                ? AppSpacing.relatedElementSpacing * 2.5
                : AppSpacing.relatedElementSpacing * 4,
          ),
          textStyle: AppTextStyles.button,
          elevation: 8,
          // Using withValues instead of deprecated withOpacity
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
            SvgPicture.asset(
              'assets/google_logo.svg',
              height: 24,
              width: 24,
            ),
            SizedBox(width: AppSpacing.relatedElementSpacing),
            // Expanded ensures the text can use remaining width; SoftWrap disabled to keep single line.
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                textAlign: TextAlign.center,
                style: AppTextStyles.button.copyWith(
                  color: AppColors.text,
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
