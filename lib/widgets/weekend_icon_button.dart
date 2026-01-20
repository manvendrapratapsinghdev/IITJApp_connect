import 'package:flutter/material.dart';
import '../screens/weekend_classes_screen.dart';
import '../services/weekend_class_service.dart';
import '../constants/theme.dart';

/// App bar icon button with animated red dot badge for weekend classes
class WeekendIconButton extends StatefulWidget {
  const WeekendIconButton({super.key});

  @override
  State<WeekendIconButton> createState() => _WeekendIconButtonState();
}

class _WeekendIconButtonState extends State<WeekendIconButton>
    with SingleTickerProviderStateMixin {
  bool _hasClasses = false;
  bool _hasConfirmedClasses = false;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize pulse animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _checkForClasses();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _checkForClasses() async {
    try {
      setState(() => _isLoading = true);
      final response = await WeekendClassService.instance.getWeekendClasses();
      if (mounted) {
        setState(() {
          _hasClasses = response.hasAnyClasses;
          _hasConfirmedClasses = response.hasConfirmedClasses;
          _isLoading = false;
        });

        // Start pulse animation only if there are confirmed classes
        if (_hasConfirmedClasses) {
          _animationController.repeat(reverse: true);
        } else {
          _animationController.stop();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasClasses = false;
          _hasConfirmedClasses = false;
          _isLoading = false;
        });
        _animationController.stop();
      }
    }
  }

  void _showWeekendClassesScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const WeekendClassesScreen(),
      ),
    ).then((_) {
      // Refresh data when screen is popped
      _checkForClasses();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(
            Icons.class_sharp,
            size: 28,
            color: AppColors.text,
          ),
          onPressed: _showWeekendClassesScreen,
        ),
        // Red dot badge - shows when classes exist, animates when confirmed classes exist
        if (_hasClasses && !_isLoading)
          Positioned(
            right: 8,
            top: 8,
            child: _hasConfirmedClasses
                ? ScaleTransition(
                    scale: _scaleAnimation,
                    child: _buildRedDot(),
                  )
                : _buildRedDot(),
          ),
      ],
    );
  }

  Widget _buildRedDot() {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: Color(0xFFEF4444), // Red
        shape: BoxShape.circle,
      ),
    );
  }
}
