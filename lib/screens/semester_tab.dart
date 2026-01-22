import 'package:flutter/material.dart';
import 'package:student/services/subject_service.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import 'subject_detail_screen.dart';
import 'faculty_screen.dart';

class SemesterTab extends StatefulWidget {
  final String? userToken;

  const SemesterTab({super.key, this.userToken});

  @override
  State<SemesterTab> createState() => _SemesterTabState();
}

class _SemesterTabState extends State<SemesterTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _hasInitialized = false;
  List<Map<String, dynamic>> subjects = [];
  bool isLoading = true;
  late final SubjectService _subjectService;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (!_hasInitialized) {
      _subjectService = SubjectService();
      fetchData();
      _hasInitialized = true;
    }
  }

  Future<void> fetchData() async {
    try {
      setState(() {
        isLoading = true;
        _errorMessage = null;
      });

      // Fetch subjects
      final subjectsData = await _subjectService.getSubjects();

      if (mounted) {
        setState(() {
          subjects = List<Map<String, dynamic>>.from(subjectsData);
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
          subjects = [];
          _errorMessage = e.toString();
        });

        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(
        //     content: Text(_errorMessage ?? 'An unexpected error occurred'),
        //     backgroundColor: AppColors.error,
        //     duration: const Duration(seconds: 4),
        //     action: SnackBarAction(
        //       label: 'Retry',
        //       onPressed: fetchData,
        //       textColor: AppColors.text,
        //     ),
        //   ),
        // );
      }
    }
  }

  String _getFacultyName(dynamic faculty) {
    if (faculty == null) return 'Unknown';

    // If faculty is a Map (object), extract the name
    if (faculty is Map<String, dynamic>) {
      return faculty['name']?.toString() ?? 'Unknown';
    }

    // If faculty is a String, it might contain extra info we want to clean up
    if (faculty is String) {
      // Extract just the name part if it contains additional info like GSM details
      // This handles cases where faculty might be "Dr. John Doe (GSM: 123456789)"
      final String facultyStr = faculty;

      // Remove any content in parentheses (like GSM details)
      final cleanName =
          facultyStr.replaceAll(RegExp(r'\s*\([^)]*\)'), '').trim();

      // If there are multiple lines, take the first line which should be the name
      final lines = cleanName.split('\n');
      return lines.first.trim();
    }

    return faculty.toString();
  }

  Widget _buildFacultySectionCard() {
    return Card(
      color: AppColors.card,
      elevation: AppSpacing.cardElevation,
      shadowColor: AppColors.text.withOpacity(0.3),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(
          color: AppColors.accent.withOpacity(0.5),
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const FacultyScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.badge,
                  color: AppColors.accent,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'All Faculty',
                      style: AppTextStyles.subheading.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'View faculty members and their details',
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: AppColors.accent,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectCard(Map<String, dynamic> subject) {
    return Card(
      color: AppColors.card,
      elevation: AppSpacing.cardElevation,
      shadowColor: AppColors.text.withOpacity(0.3),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(
          color: AppColors.border.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SubjectDetailScreen(
                subjectId: subject['subject_id'],
                subjectName: subject['name']?.toString(),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject['name']?.toString() ?? 'Untitled Subject',
                      style: AppTextStyles.subheading.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Faculty: ${_getFacultyName(subject['faculty'])} • Credits: ${subject['credits']}',
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: AppColors.accent,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required by AutomaticKeepAliveClientMixin
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: fetchData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Trimester Subjects',
                style: AppTextStyles.heading.copyWith(
                  fontSize: 24,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: AppSpacing.sectionSpacing),
              if (isLoading)
                Center(
                    child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.text)))
              else if (subjects.isEmpty)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.school_outlined,
                        size: 64,
                        color: AppColors.accent,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage ?? 'No subjects available',
                        style: AppTextStyles.subheading,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                ...subjects.map(_buildSubjectCard),
              const SizedBox(height: AppSpacing.sectionSpacing),
              Text(
                'Faculty',
                style: AppTextStyles.heading.copyWith(
                  fontSize: 24,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: AppSpacing.sectionSpacing),
              _buildFacultySectionCard(),
            ],
          ),
        ),
      ),
    );
  }
}
