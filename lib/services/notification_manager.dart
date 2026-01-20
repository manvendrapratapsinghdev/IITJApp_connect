import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/system_style_notification.dart';

class NotificationManager {
  static final NotificationManager _instance = NotificationManager._();
  static NotificationManager get instance => _instance;
  NotificationManager._();

  OverlayEntry? _currentOverlay;
  bool _isVisible = false;

  // Store the global key for the navigator
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Show a system-style notification
  void show({
    required BuildContext context,
    required String title,
    required String message,
    String? type,
    VoidCallback? onTap,
    Duration displayDuration = const Duration(seconds: 4),
  }) {
    // Hide any existing notification first
    hide();

    final navigator = Navigator.of(context);
    if (!navigator.mounted) return;

    // Use a stateful builder to handle the animation
    _currentOverlay = OverlayEntry(
      builder: (overlayContext) => _NotificationWidget(
        title: title,
        message: message,
        type: type,
        onTap: () {
          hide();
          onTap?.call();
        },
        onDismiss: () => hide(),
        displayDuration: displayDuration,
      ),
    );

    // Show the notification
    navigator.overlay?.insert(_currentOverlay!);
    _isVisible = true;
  }

  /// Hide the current notification
  void hide() {
    if (_isVisible && _currentOverlay != null) {
      _currentOverlay?.remove();
      _currentOverlay = null;
      _isVisible = false;
    }
  }
}

class _NotificationWidget extends StatefulWidget {
  final String title;
  final String message;
  final String? type;
  final VoidCallback onTap;
  final VoidCallback onDismiss;
  final Duration displayDuration;

  const _NotificationWidget({
    required this.title,
    required this.message,
    this.type,
    required this.onTap,
    required this.onDismiss,
    required this.displayDuration,
  });

  @override
  _NotificationWidgetState createState() => _NotificationWidgetState();
}

class _NotificationWidgetState extends State<_NotificationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  Timer? _autoHideTimer;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );

    _animationController.forward();

    if (widget.displayDuration != Duration.zero) {
      _autoHideTimer = Timer(widget.displayDuration, () {
        _animationController.reverse().then((_) {
          widget.onDismiss();
        });
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _autoHideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SystemStyleNotification(
      title: widget.title,
      message: widget.message,
      type: widget.type,
      onTap: widget.onTap,
      onDismiss: widget.onDismiss,
      animation: _animationController,
    );
  }
}
