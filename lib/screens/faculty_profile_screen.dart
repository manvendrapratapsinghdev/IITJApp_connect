import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../models/faculty_models.dart';
import '../utils/utilities.dart';
import 'webview_screen.dart';

class FacultyProfileScreen extends StatelessWidget {
  final FlattenedFacultyEntry entry;

  const FacultyProfileScreen({super.key, required this.entry});

  FacultyMember get member => entry.member;
  FacultyDepartment get department => entry.department;

  @override
  Widget build(BuildContext context) {
    final scholar = member.googleScholar;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Faculty Profile', style: AppTextStyles.heading),
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
        elevation: AppSpacing.headerElevation,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding / 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(context),
            const SizedBox(height: AppSpacing.sectionSpacing),
            _buildExpertiseSection(),
            const SizedBox(height: AppSpacing.sectionSpacing),
            if (scholar != null && scholar.status == 'success')
              _buildScholarMetricsSection(scholar),
            SizedBox(height: AppSpacing.sectionSpacing),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Card(
      color: AppColors.card,
      elevation: AppSpacing.cardElevation,
      shadowColor: AppColors.text.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(color: AppColors.border.withOpacity(0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              member.name,
              style: AppTextStyles.heading.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 4),
            Text(
              member.designation,
              style: AppTextStyles.body.copyWith(
                color: AppColors.accent,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Department: ',
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: department.name,
                    style: AppTextStyles.body,
                  ),
                ],
              ),
            ),
            if (member.email != null && member.email!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => Utilities.openMail(context, member.email!),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.email_outlined,
                          size: 18,
                          color: AppColors.linkColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          member.email!,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.linkColor,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 2),
                  IconButton(
                    icon: Icon(
                      Icons.content_copy,
                      size: 18,
                      color: AppColors.accent,
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: member.email!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Email copied to clipboard'),
                          duration: Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                    tooltip: 'Copy email',
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                if (member.irinsUrl != null && member.irinsUrl!.isNotEmpty)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => WebViewScreen(
                              url: member.irinsUrl!,
                              title: 'IRINS Profile',
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.blue),
                        foregroundColor: Colors.blue,
                        backgroundColor: Colors.blue.withOpacity(0.1),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('IRINS Profile'),
                    ),
                  ),
                if (member.irinsUrl != null && 
                    member.irinsUrl!.isNotEmpty && 
                    member.googleScholar?.status == 'success')
                  const SizedBox(width: 12),
                if (member.googleScholar?.status == 'success')
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final name = member.googleScholar?.name ?? member.name;
                        final query = Uri.encodeQueryComponent(name);
                        final url = 'https://scholar.google.com/scholar?q=$query';
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => WebViewScreen(
                              url: url,
                              title: 'Google Scholar',
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Scholar Profile'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpertiseSection() {
    if (member.expertise.isEmpty) return const SizedBox.shrink();

    return Card(
      color: AppColors.card,
      elevation: AppSpacing.smallCardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(color: AppColors.border.withOpacity(0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Expertise & Research Areas',
              style: AppTextStyles.subheading,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: AppSpacing.relatedElementSpacing * 2,
              runSpacing: AppSpacing.relatedElementSpacing * 2,
              children: member.expertise.map(
                (e) => Chip(
                  label: Text(
                    e,
                    style: AppTextStyles.body.copyWith(color: AppColors.text),
                  ),
                  backgroundColor: AppColors.background,
                  side: BorderSide(
                    color: AppColors.border.withOpacity(0.4),
                  ),
                ),
              ).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScholarMetricsSection(GoogleScholarProfile scholar) {
    final citationAll = scholar.citations?.all;
    final citationFive = scholar.citations?.lastFiveYears;
    final hAll = scholar.hIndex?.all;
    final hFive = scholar.hIndex?.lastFiveYears;
    final i10All = scholar.i10Index?.all;
    final i10Five = scholar.i10Index?.lastFiveYears;

    Widget buildMetricRow(String title, int? value) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.accent.withOpacity(0.3)),
              ),
              child: Text(
                value?.toString() ?? '-',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      color: AppColors.card,
      elevation: AppSpacing.smallCardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(color: AppColors.border.withOpacity(0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Scholarly Metrics (Google Scholar)',
              style: AppTextStyles.subheading,
            ),
            const SizedBox(height: 16),
            buildMetricRow('Citations (all)', citationAll),
            buildMetricRow('Citations (last 5 years)', citationFive),
            buildMetricRow('h-index (all)', hAll),
            buildMetricRow('h-index (last 5 years)', hFive),
            buildMetricRow('i10-index (all)', i10All),
            buildMetricRow('i10-index (last 5 years)', i10Five),
          ],
        ),
      ),
    );
  }
}
