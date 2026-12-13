import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/time_utils.dart';
import '../../../../domain/enums/exam_type.dart';
import '../../application/calendar_entry.dart';
import 'month_grid.dart';

/// One agenda line: type color bar, title, subtitle and time.
class AgendaTile extends StatelessWidget {
  const AgendaTile({super.key, required this.entry});

  final CalendarEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final color = entryTypeColor(context, entry.type);

    final title = switch (entry.type) {
      CalendarEntryType.assignment => strings.deadlineEntry(entry.title),
      CalendarEntryType.exam =>
        strings.examTitle(entry.examType ?? ExamType.quiz, entry.title),
      _ => entry.title,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    if (entry.subtitle != null)
                      Text(
                        entry.subtitle!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Text(
                  strings.time(
                    formatHhmm(entry.time.hour, entry.time.minute),
                  ),
                  style: theme.textTheme.labelMedium?.copyWith(color: color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
