import 'package:flutter/material.dart';
import 'package:student/services/analytics_service.dart';

class TrackedElevatedButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;
  final String buttonName;
  final AnalyticsService _analyticsService = AnalyticsService();

  TrackedElevatedButton({
    required this.onPressed,
    required this.child,
    required this.buttonName,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        _analyticsService.logClick(buttonName);
        onPressed();
      },
      child: child,
    );
  }
}
