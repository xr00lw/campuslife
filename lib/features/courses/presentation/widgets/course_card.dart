import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../data/models/course_summary.dart';

/// Course row: color bar, title, instructor/schedule, activity and credits.
class CourseCard extends StatelessWidget {
  const CourseCard({super.key, required this.summary});

  final CourseSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final course = summary.course;
    final color = colorFromHex(course.colorHex);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(AppRoutes.courseDetailsPath(course.id)),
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
                      Text(course.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        _subtitle(strings),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        strings.activityLine(
                          summary.pendingAssignments,
                          summary.projectCount,
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Center(child: _CreditsChip(course.credits, color)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle(AppStrings strings) {
    final instructor = summary.course.instructor;
    if (summary.sessions.isEmpty) return instructor;

    final days = summary.sessions.map((s) => s.dayOfWeek).toSet().toList();
    final schedule = strings.scheduleLine(days, summary.sessions.first.startTime);
    return '$instructor • $schedule';
  }
}

class _CreditsChip extends StatelessWidget {
  const _CreditsChip(this.credits, this.color);

  final int credits;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        strings.creditCount(credits),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
      ),
    );
  }
}
