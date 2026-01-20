import 'package:flutter/material.dart';
import '../constants/theme.dart';

class CenterPopupNotification extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final String? type;

  const CenterPopupNotification({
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
      color: AppColors.text.withOpacity(0.5), // Semi-transparent background
      child: GestureDetector(
        onTap: onDismiss, // Dismiss when tapping outside
        child: Center(
          child: GestureDetector(
            onTap: onTap, // Handle tap on notification
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              width: double.infinity,
              constraints: BoxConstraints(
                maxWidth: 400, // Limit max width on larger screens
              ),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.text.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Colored header
                    Container(
                      width: double.infinity,
                      color: _getHeaderColor(),
                      height: 4,
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              _buildIcon(),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: AppTextStyles.heading.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.text,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      message,
                                      style: AppTextStyles.body.copyWith(
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: onDismiss,
                                child: Text(
                                  'Dismiss',
                                  style: TextStyle(color: AppColors.text),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: onTap,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _getHeaderColor(),
                                  foregroundColor: AppColors.text,
                                ),
                                child: const Text('View'),
                              ),
                            ],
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
        return AppColors.success;
      case 'new_announcement':
        return AppColors.accent;
      case 'new_note':
        return AppColors.text;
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: color,
        size: 32,
      ),
    );
  }
}
