import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../application/course_filter.dart';
import '../../application/courses_providers.dart';

/// Horizontally scrolling filter chips (All, Sat/Mon, With project).
class CourseFilterChips extends ConsumerWidget {
  const CourseFilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final strings = AppStrings.of(context);
    final selected = ref.watch(courseFilterProvider);

    String label(CourseFilter filter) => switch (filter) {
          CourseFilter.all => strings.filterAll,
          CourseFilter.satMon => strings.filterSatMon,
          CourseFilter.withProject => strings.filterWithProject,
        };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in CourseFilter.values) ...[
            ChoiceChip(
              label: Text(label(filter)),
              selected: filter == selected,
              showCheckmark: false,
              selectedColor: scheme.primary,
              backgroundColor: scheme.surface,
              side: BorderSide(color: scheme.outline),
              labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: filter == selected
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                  ),
              onSelected: (_) =>
                  ref.read(courseFilterProvider.notifier).select(filter),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
