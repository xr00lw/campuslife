import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../data/models/class_session.dart';
import '../../../../domain/enums/assignment_status.dart';
import '../../../../shared/widgets/status_badge.dart';

/// One timetable entry: color bar, course, room/instructor and time range.
class TimetableCard extends StatelessWidget {
  const TimetableCard({
    super.key,
    required this.classSession,
    required this.hasConflict,
  });

  final ClassSession classSession;
  final bool hasConflict;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final course = classSession.course;
    final session = classSession.session;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: colorFromHex(course.colorHex)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${strings.classroom(session.classroom)} • ${course.instructor}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (hasConflict) ...[
                      const SizedBox(height: 6),
                      StatusBadge(
                        status: AssignmentStatus.extended,
                        label: strings.conflict,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Text(
                  strings.timeRange(session.startTime, session.endTime),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Red "now" line shown between the past and upcoming classes of today.
class NowMarker extends StatelessWidget {
  const NowMarker({super.key, required this.timeText});

  final String timeText;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Row(
      children: [
        Expanded(child: Divider(color: color, thickness: 1.5)),
        const SizedBox(width: 8),
        Text(
          AppStrings.of(context).nowMarker(timeText),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
              ),
        ),
      ],
    );
  }
}
