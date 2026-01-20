import 'package:flutter/material.dart';
import '../constants/theme.dart';

class UserAvatar extends StatelessWidget {
  final String? profilePicture;
  final String fullName;
  final double radius;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? textColor;

  const UserAvatar({
    Key? key,
    this.profilePicture,
    required this.fullName,
    this.radius = 16,
    this.onTap,
    this.backgroundColor,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final avatarWidget = CircleAvatar(
      radius: radius,
      backgroundColor:
          backgroundColor ?? AppColors.lightAccent.withOpacity(0.2),
      backgroundImage:
          profilePicture != null ? NetworkImage(profilePicture!) : null,
      child: profilePicture == null
          ? Text(
              fullName.isNotEmpty ? fullName[0].toUpperCase() : 'U',
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.bold,
                color: textColor ?? AppColors.lightAccent,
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
