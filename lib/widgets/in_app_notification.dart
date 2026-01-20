import 'package:flutter/material.dart';
import '../constants/theme.dart';

class InAppNotification extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final String? type;

  const InAppNotification({
    Key? key,
    required this.title,
    required this.message,
    this.onTap,
    this.onDismiss,
    this.type,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: Dismissible(
        key: Key(DateTime.now().toString()),
        direction: DismissDirection.up,
        onDismissed: (_) => onDismiss?.call(),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            margin: EdgeInsets.fromLTRB(
                16, MediaQuery.of(context).padding.top + 8, 16, 0),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.text.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _buildIcon(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                ],
              ),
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
