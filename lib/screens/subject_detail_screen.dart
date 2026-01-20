import 'package:flutter/material.dart';
import '../utils/utilities.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../models/subject_detail.dart';
import '../services/subject_service.dart';
import './subject_notes_screen.dart';
import '../widgets/hyperlink_text.dart';

class SubjectDetailScreen extends StatefulWidget {
  final int subjectId;
  final String? subjectName;
  const SubjectDetailScreen(
      {super.key,
      required this.subjectId,
      this.subjectName = 'Subject Details'});

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  late final SubjectService _subjectService;
  late Future<SubjectDetail> _subjectDetailFuture;

  @override
  void initState() {
    super.initState();
    _subjectService = SubjectService();
    _subjectDetailFuture = _subjectService.getSubjectDetail(widget.subjectId);
  }

  Widget _buildCard({
    required Widget child,
    EdgeInsets? margin,
  }) {
    return Card(
      color: AppColors.card,
      elevation: AppSpacing.cardElevation,
      margin:
          margin ?? const EdgeInsets.only(bottom: AppSpacing.sectionSpacing),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(
          color: AppColors.accent,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        title: FutureBuilder<SubjectDetail>(
          future: _subjectDetailFuture,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Text(snapshot.data!.name, style: AppTextStyles.heading);
            }
            return Text('Subject Details', style: AppTextStyles.heading);
          },
        ),
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
        elevation: AppSpacing.headerElevation,
      ),
      body: Container(
        color: AppColors.background, // Background extends edge-to-edge
        child: SafeArea(
          top: false, // Let AppBar handle top safe area
          child: FutureBuilder<SubjectDetail>(
            future: _subjectDetailFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.text),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Loading subject details...',
                        style: AppTextStyles.body,
                      ),
                    ],
                  ),
                );
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error: ${snapshot.error}',
                    style: AppTextStyles.body.copyWith(color: AppColors.error),
                  ),
                );
              }

              if (!snapshot.hasData) {
                return Center(
                  child: Text(
                    'No subject details available.',
                    style: AppTextStyles.noText,
                  ),
                );
              }

              final subject = snapshot.data!;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Credits, Faculty, Description & Schedule Card (combined)
                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.school, color: AppColors.text),
                              const SizedBox(width: 16),
                              Text(
                                'Credits: ${subject.credits}',
                                style: AppTextStyles.subheading.copyWith(
                                    fontSize: 22, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Divider(
                              color: AppColors.border), // Line after credits
                          const SizedBox(height: 8),
                          if (subject.classSchedule != null) ...[
                            Text('Schedule',
                                style: AppTextStyles.subheading.copyWith(
                                    fontSize: 22, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 8),
                            Text(
                              subject.getScheduleDisplay() ??
                                  'No schedule available',
                              style: AppTextStyles.body.copyWith(fontSize: 18),
                            ),
                            const SizedBox(height: 8),
                            Divider(
                                color: AppColors.border), // Line after schedule
                          ],
                          const SizedBox(height: 8),
                          Text('Faculty',
                              style: AppTextStyles.subheading.copyWith(
                                  fontSize: 22, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          if (subject.faculty != null) ...[
                            Text(
                              subject.faculty!.name,
                              style: AppTextStyles.body.copyWith(fontSize: 18),
                            ),
                            if (subject.faculty!.email != null)
                              GestureDetector(
                                onTap: () => Utilities.openMail(
                                  context,
                                  subject.faculty!.email!,
                                ),
                                child: Text(
                                  subject.faculty!.email!,
                                  style:
                                      AppTextStyles.link.copyWith(fontSize: 18),
                                ),
                              ),
                          ] else ...[
                            Text('N/A',
                                style:
                                    AppTextStyles.body.copyWith(fontSize: 18)),
                          ],
                          // Line after faculty
                          if (subject.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Divider(color: AppColors.accent),
                            Text('Description',
                                style: AppTextStyles.subheading.copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                )),
                            const SizedBox(height: 8),
                            HyperlinkText(
                              subject.description,
                              style: AppTextStyles.body.copyWith(fontSize: 18),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Join Class Button (full width, 40px height, 20px top space)
                    if (subject.classLinks != null &&
                        (subject.classLinks!.zoom != null ||
                            subject.classLinks!.classroom != null))

                      // Notes Button (full width, open folder icon, trailing arrow)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.card,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                    color: AppColors.accent, width: 2),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SubjectNotesScreen(
                                    subjectId: widget.subjectId,
                                  ),
                                ),
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.folder_open, color: AppColors.text),
                                const SizedBox(width: 10),
                                Text(
                                  'Notes',
                                  style: AppTextStyles.subheading.copyWith(
                                    color: AppColors.text,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Icon(Icons.arrow_forward_ios,
                                    color: AppColors.text, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.only(top: 20.0, bottom: 20.0),
                      child: SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.card,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                              side:
                                  BorderSide(color: AppColors.accent, width: 2),
                            ),
                          ),
                          onPressed: () {
                            final url = subject.classLinks!.zoom ??
                                subject.classLinks!.classroom;
                            if (url != null) {
                              Utilities.openUrl(context, url);
                            }
                          },
                          child: Text(
                            'Join Class',
                            style: AppTextStyles.subheading
                                .copyWith(color: AppColors.accent),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
