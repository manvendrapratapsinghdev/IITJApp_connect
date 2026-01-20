import 'package:flutter/material.dart';
import '../models/weekend_class.dart';
import '../constants/theme.dart';
import '../constants/spacing.dart';

/// Widget to display a single weekend class card with status indicator
class ClassCardWidget extends StatelessWidget {
  final WeekendClass classData;
  final VoidCallback onTap;

  const ClassCardWidget({
    super.key,
    required this.classData,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      elevation: AppSpacing.smallCardElevation,
      shadowColor: AppColors.text.withOpacity(0.2),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.smallCardBorderRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.smallCardBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Status indicator dot
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: classData.getStatusColor(),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 16),

              // Class information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Class name
                    Text(
                      classData.name,
                      style: AppTextStyles.subheading,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Status text
                    Text(
                      classData.getStatusText(),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: classData.getStatusColor(),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Navigation arrow
              Icon(
                Icons.arrow_forward_ios,
                color: AppColors.description,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
