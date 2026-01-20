import 'package:flutter/material.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../services/schedule_service.dart';
import '../utils/utilities.dart';
import './subject_detail_screen.dart';

class ScheduleListPage extends StatefulWidget {
  final String? userToken;

  const ScheduleListPage({Key? key, this.userToken}) : super(key: key);

  @override
  State<ScheduleListPage> createState() => _ScheduleListPageState();
}

class _ScheduleListPageState extends State<ScheduleListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScheduleService _scheduleService;

  List<Map<String, dynamic>> _quizzes = [];
  List<Map<String, dynamic>> _assignments = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scheduleService = ScheduleService();
    _fetchSchedules();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchSchedules({bool isForce = false}) async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final schedules = await _scheduleService.getSchedules(isForce);

      setState(() {
        _quizzes = schedules
            .where((schedule) =>
                schedule['type']?.toString().toLowerCase() == 'quiz')
            .toList();
        _assignments = schedules
            .where((schedule) =>
                schedule['type']?.toString().toLowerCase() == 'assignment')
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _quizzes = [];
        _assignments = [];
        _errorMessage = e.toString();
      });
    }
  }

  /// Handles pull-to-refresh functionality
  Future<void> _onRefresh() async {
    await _fetchSchedules(isForce: true);
  }

  /// Returns the appropriate color based on the number of days left
  /// Green: > 7 days, Yellow: 6-7 days, Orange: 2-5 days, Red: < 2 days
  Color _getCardColorByDaysLeft(int daysLeft) {
    if (daysLeft >= 7) {
      return AppColors.priorityGreen;
    } else if (daysLeft >= 3) {
      return AppColors.priorityYellow;
    } else if (daysLeft > 1) {
      return AppColors.priorityOrange;
    } else {
      return AppColors.priorityRed;
    }
  }

  Widget _buildScheduleList(List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _onRefresh,
        color: AppColors.text,
        backgroundColor: AppColors.background,
        child: ListView(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.event_busy,
                      size: 64,
                      color: AppColors.text,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No schedules found',
                      style: AppTextStyles.subheading,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pull down to refresh',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.text,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppColors.text,
      backgroundColor: AppColors.background,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final date = (item['date']?.toString() ?? '').parseDate();
          final remainingDays = Utilities.calculateDaysRemaining(date);
          final remainingHours = Utilities.calculateHoursRemaining(date);
          final remainingMinutes = Utilities.calculateMinutesRemaining(date);
          final dayName = Utilities.getDayName(date ?? DateTime.now());
          final displayedDate = Utilities.formatDateMMM(date ?? DateTime.now());
          dynamic finalText;
          dynamic remainingValue;
          if (remainingDays > 0) {
            finalText = 'days';
            remainingValue = remainingDays;
          } else if (remainingHours > 0) {
            finalText = 'hours';
            remainingValue = remainingHours;
          } else if (remainingMinutes > 0) {
            finalText = 'minutes';
            remainingValue = remainingMinutes;
          } else {
            finalText = '';
            remainingValue = 0;
          }
          return Card(
            color: AppColors.card,
            elevation: AppSpacing.cardElevation,
            shadowColor: AppColors.text.withOpacity(0.3),
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
              side: BorderSide(
                color: AppColors.border.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title']?.toString() ?? 'Untitled',
                          style: AppTextStyles.subheading,
                        ),
                        if (item['subject']?['name'] != null) ...[
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () {
                              if (item['subject']?['id'] != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SubjectDetailScreen(
                                      subjectId: item['subject']['id'],
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Text(
                              item['subject']['name'],
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.text,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: dayName,
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.accent,
                                ),
                              ),
                              TextSpan(
                                text: ', ',
                                style: AppTextStyles.body,
                              ),
                              TextSpan(
                                text: displayedDate,
                                style: AppTextStyles.body,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _getCardColorByDaysLeft(remainingDays),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          remainingValue.toString(),
                          style: AppTextStyles.heading
                              .copyWith(color: AppColors.text),
                        ),
                        Text(
                          finalText,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            // labelPadding: const EdgeInsets.symmetric(vertical: 16), // Add more vertical padding
            labelStyle: AppTextStyles.subheading,
            unselectedLabelStyle: AppTextStyles.body.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
            tabs: [
              Tab(
                  text: _quizzes.length > 0
                      ? 'Quizzes (${_quizzes.length})'
                      : 'Quizzes'),
              Tab(
                  text: _assignments.length > 0
                      ? 'Assignments (${_assignments.length})'
                      : 'Assignments'),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.text,
                ),
              ),
            )
          : _errorMessage != null
              ? ListView(
                  padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding),
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: AppColors.error,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Error Loading Schedules',
                              style: AppTextStyles.heading,
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                _errorMessage!,
                                style: AppTextStyles.body,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _fetchSchedules,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildScheduleList(_quizzes),
                    _buildScheduleList(_assignments),
                  ],
                ),
    );
  }
}
