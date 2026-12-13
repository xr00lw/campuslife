import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../data/models/assignment_item.dart';
import '../../../../domain/enums/assignment_status.dart';
import '../../../../shared/widgets/status_badge.dart';

/// Assignment summary with status badge, checklist progress and due date.
class AssignmentCard extends StatelessWidget {
  const AssignmentCard({super.key, required this.item});

  final AssignmentItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final style = context.statusColors.of(item.status);

    final deadline = item.effectiveDeadline;
    final daysLeft = DateUtils.dateOnly(deadline)
        .difference(DateUtils.dateOnly(DateTime.now()))
        .inDays;
    final dateText = AppDateFormat.dayMonth(deadline, strings.locale);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.assignment.title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (_badgeLabel(strings, dateText) case final label?)
                  StatusBadge(status: item.status, label: label),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${item.course.title} • ${strings.progress(item.doneCount, item.totalCount)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              strings.dueLine(dateText, daysLeft),
              style: theme.textTheme.bodyMedium?.copyWith(color: style.fg),
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: item.progress,
                minHeight: 6,
                color: style.fg,
                backgroundColor: theme.colorScheme.outlineVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _badgeLabel(AppStrings strings, String dateText) {
    return switch (item.status) {
      AssignmentStatus.extended => strings.extendedUntil(dateText),
      AssignmentStatus.overdue => strings.overdue,
      _ => null,
    };
  }
}
