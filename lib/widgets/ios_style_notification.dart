import 'package:flutter/material.dart';
import '../constants/theme.dart';

class IOSStyleNotification extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final String? type;

  const IOSStyleNotification({
    Key? key,
    required this.title,
    required this.message,
    this.onTap,
    this.onDismiss,
    this.type,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Material(
        color: AppColors.transparent,
        child: GestureDetector(
          onTap: onTap,
          onVerticalDragEnd: (details) {
            if (details.primaryVelocity! < 0) {
              onDismiss?.call();
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.card.withOpacity(0.98),
              border: Border(
                bottom: BorderSide(
                  color: AppColors.text.withOpacity(0.1),
                  width: 0.5,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Status bar spacing
                SizedBox(height: topPadding),
                // Content
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Row(
                    children: [
                      _buildIcon(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              style: AppTextStyles.subheading.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              message,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.text,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right,
                        color: AppColors.text,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    IconData icon;
    Color color;

    switch (type?.toLowerCase()) {
      case 'success':
        icon = Icons.check_circle;
        color = AppColors.success;
        break;
      case 'error':
        icon = Icons.error;
        color = AppColors.error;
        break;
      case 'warning':
        icon = Icons.warning;
        color = AppColors.accent;
        break;
      case 'new_post':
        icon = Icons.post_add;
        color = AppColors.text;
        break;
      case 'new_announcement':
        icon = Icons.campaign;
        color = AppColors.text;
        break;
      case 'new_note':
        icon = Icons.note;
        color = AppColors.text;
        break;
      default:
        icon = Icons.notifications;
        color = AppColors.text;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        color: color,
        size: 24,
      ),
    );
  }
}
