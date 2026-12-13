import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/database/app_database.dart';
import '../../application/course_details_providers.dart';

/// Course info and its weekly sessions.
class OverviewTab extends ConsumerWidget {
  const OverviewTab({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final sessions =
        ref.watch(courseSessionsProvider(course.id)).valueOrNull ?? const [];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                _InfoRow(strings.instructorLabel, course.instructor),
                _InfoRow(
                  strings.creditsLabel,
                  strings.creditCount(course.credits),
                ),
                if (course.defaultRoom != null)
                  _InfoRow(strings.defaultRoomLabel, course.defaultRoom!),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(strings.weeklySessions, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        if (sessions.isEmpty)
          Text(
            strings.noSessions,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          for (final session in sessions) ...[
            Card(
              child: ListTile(
                title: Text(strings.dayName(session.dayOfWeek)),
                subtitle: Text(strings.classroom(session.classroom)),
                trailing: Text(
                  strings.timeRange(session.startTime, session.endTime),
                  style: theme.textTheme.labelMedium,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            label,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
