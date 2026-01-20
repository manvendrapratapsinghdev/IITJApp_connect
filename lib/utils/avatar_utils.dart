import 'package:flutter/material.dart';
import '../constants/theme.dart';

class AvatarUtils {
  /// Creates a user avatar widget with profile picture or initials
  ///
  /// [profilePicture] - Optional URL for the user's profile picture
  /// [fullName] - User's full name, used to generate initials
  /// [radius] - Radius of the avatar circle (default: 16)
  /// [onTap] - Optional callback when avatar is tapped
  /// [backgroundColor] - Custom background color (optional)
  /// [textColor] - Custom text color for initials (optional)
  static Widget buildUserAvatar({
    String? profilePicture,
    required String fullName,
    double radius = 16,
    VoidCallback? onTap,
    Color? backgroundColor,
    Color? textColor,
  }) {
    final avatarWidget = CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? AppColors.accent.withOpacity(0.2),
      backgroundImage:
          profilePicture != null ? NetworkImage(profilePicture) : null,
      child: profilePicture == null
          ? Text(
              fullName.isNotEmpty ? fullName[0].toUpperCase() : 'U',
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.bold,
                color: textColor ?? AppColors.text,
              ),
            )
          : null,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: avatarWidget,
      );
    }

    return avatarWidget;
  }
}
