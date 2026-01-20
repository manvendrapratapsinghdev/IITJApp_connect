import 'package:flutter/material.dart';
import '../models/weekend_class.dart';
import '../services/weekend_class_service.dart';
import '../widgets/class_card_widget.dart';
import '../screens/subject_detail_screen.dart';
import '../constants/theme.dart';
import '../constants/spacing.dart';

/// Full screen displaying weekend classes with Saturday and Sunday tabs
class WeekendClassesScreen extends StatefulWidget {
  const WeekendClassesScreen({super.key});

  @override
  State<WeekendClassesScreen> createState() => _WeekendClassesScreenState();
}

class _WeekendClassesScreenState extends State<WeekendClassesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  WeekendClassResponse? _response;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // Determine default tab based on current day
    final now = DateTime.now();
    final initialTab = now.weekday == DateTime.sunday ? 1 : 0;

    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: initialTab,
    );

    _fetchWeekendClasses();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchWeekendClasses({bool isForce = false}) async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final response = await WeekendClassService.instance
          .getWeekendClasses(isForce: isForce);

      if (mounted) {
        setState(() {
          _response = response;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().toLowerCase().contains('not found')
              ? 'NOT_FOUND'
              : 'ERROR';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Count confirmed classes for each day
    final saturdayConfirmed = _response?.saturdayClasses
            .where((c) => c.status.toLowerCase() == 'confirm')
            .length ??
        0;
    final sundayConfirmed = _response?.sundayClasses
            .where((c) => c.status.toLowerCase() == 'confirm')
            .length ??
        0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: 0, // Remove the title bar space
        backgroundColor: AppColors.background,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60), // Increase tab bar height
          child: TabBar(
            controller: _tabController,
            labelColor: AppColors.text,
            unselectedLabelColor: AppColors.text,
            indicatorColor: AppColors.accent,
            indicatorWeight: 4,
            labelStyle: AppTextStyles.subheading,
            unselectedLabelStyle: AppTextStyles.body.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
            tabs: [
              Tab(
                  text: saturdayConfirmed > 0
                      ? 'Saturday ($saturdayConfirmed)'
                      : 'Saturday'),
              Tab(
                  text: sundayConfirmed > 0
                      ? 'Sunday ($sundayConfirmed)'
                      : 'Sunday'),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? _buildLoadingState()
          : _errorMessage != null
              ? _buildErrorState()
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildClassList(
                        _response?.saturdayClasses ?? [], 'Saturday'),
                    _buildClassList(_response?.sundayClasses ?? [], 'Sunday'),
                  ],
                ),
    );
  }

  Widget _buildClassList(List<WeekendClass> classes, String day) {
    if (classes.isEmpty) {
      return _buildEmptyState(day);
    }

    return RefreshIndicator(
      onRefresh: () => _fetchWeekendClasses(isForce: true),
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding),
        itemCount: classes.length,
        itemBuilder: (context, index) {
          final classItem = classes[index];
          return ClassCardWidget(
            classData: classItem,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SubjectDetailScreen(
                    subjectId: classItem.subjectId,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: CircularProgressIndicator(
        strokeWidth: 3,
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
      ),
    );
  }

  Widget _buildEmptyState(String day) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_available,
            size: 64,
            color: AppColors.description.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No Classes on $day',
            style: AppTextStyles.subheading,
          ),
          const SizedBox(height: 8),
          Text(
            'Pull down to refresh',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.description,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    final isNotFound = _errorMessage == 'NOT_FOUND';

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isNotFound ? Icons.event_available : Icons.error_outline,
            size: 64,
            color: isNotFound
                ? AppColors.description.withOpacity(0.5)
                : AppColors.error,
          ),
          const SizedBox(height: 16),
          Text(
            isNotFound ? 'Upcoming Feature' : 'Something Went Wrong',
            style: AppTextStyles.subheading,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              isNotFound
                  ? 'The feature is under development and will be available soon.'
                  : 'Unable to load weekend classes. Please try again.',
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
          ),
          if (!isNotFound) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _fetchWeekendClasses(isForce: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}
