import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../data/models/exam_item.dart';

/// Highlighted card for the next upcoming exam.
class ExamCard extends StatelessWidget {
  const ExamCard({super.key, required this.item});

  final ExamItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final accent = theme.colorScheme.tertiary;

    final examDate = item.exam.examDate;
    final daysLeft = DateUtils.dateOnly(examDate)
        .difference(DateUtils.dateOnly(DateTime.now()))
        .inDays;
    final dateText = AppDateFormat.dayMonth(examDate, strings.locale);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        border: Border.all(color: accent),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Icon(Icons.star_border, color: accent),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.examTitle(item.type, item.course.title),
                  style: theme.textTheme.titleMedium?.copyWith(color: accent),
                ),
                const SizedBox(height: 2),
                Text(
                  strings.examLine(dateText, item.exam.classroom, daysLeft),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
