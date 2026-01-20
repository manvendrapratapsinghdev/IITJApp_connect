import 'package:flutter/material.dart';
import '../constants/theme.dart';

class SystemStyleNotification extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final String? type;
  final Animation<double> animation;

  const SystemStyleNotification({
    Key? key,
    required this.title,
    required this.message,
    this.onTap,
    this.onDismiss,
    this.type,
    required this.animation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutQuart,
            reverseCurve: Curves.easeInQuart,
          )),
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
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.text.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Colored top bar
                    Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: _getHeaderColor(),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12),
                        ),
                      ),
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(12),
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
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
        ),
      ),
    );
  }

  Color _getHeaderColor() {
    switch (type?.toLowerCase()) {
      case 'success':
        return AppColors.success;
      case 'error':
        return AppColors.error;
      case 'warning':
        return AppColors.accent;
      case 'new_post':
      case 'new_announcement':
      case 'new_note':
      default:
        return AppColors.text;
    }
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
