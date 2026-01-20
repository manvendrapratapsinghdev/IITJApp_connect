import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/in_app_notification.dart';

class InAppNotificationManager {
  static final InAppNotificationManager _instance =
      InAppNotificationManager._();
  static InAppNotificationManager get instance => _instance;
  InAppNotificationManager._();

  OverlayEntry? _currentOverlay;
  bool _isVisible = false;
  Timer? _autoHideTimer;

  /// Show an in-app notification
  void show({
    required BuildContext context,
    required String title,
    required String message,
    String? type,
    VoidCallback? onTap,
    Duration duration = const Duration(seconds: 3),
  }) {
    // Hide any existing notification first
    hide();

    // Create new overlay entry
    _currentOverlay = OverlayEntry(
      builder: (context) => _buildAnimatedNotification(
        title: title,
        message: message,
        type: type,
        onTap: () {
          hide();
          onTap?.call();
        },
      ),
    );

    // Show the notification
    Overlay.of(context).insert(_currentOverlay!);
    _isVisible = true;

    // Set up auto-hide timer
    _autoHideTimer = Timer(duration, () {
      hide();
    });
  }

  /// Hide the current notification if visible
  void hide() {
    _autoHideTimer?.cancel();
    _autoHideTimer = null;

    if (_isVisible) {
      _currentOverlay?.remove();
      _currentOverlay = null;
      _isVisible = false;
    }
  }

  Widget _buildAnimatedNotification({
    required String title,
    required String message,
    String? type,
    VoidCallback? onTap,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, -100 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: InAppNotification(
        title: title,
        message: message,
        type: type,
        onTap: onTap,
        onDismiss: hide,
      ),
    );
  }
}
