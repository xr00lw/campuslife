import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/empty_state.dart';
import '../application/courses_providers.dart';
import 'widgets/add_course_sheet.dart';
import 'widgets/course_card.dart';
import 'widgets/course_filter_chips.dart';

/// Course list with search and filter chips.
class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final all = ref.watch(courseSummariesProvider).valueOrNull ?? const [];
    final credits = all.fold<int>(0, (sum, s) => sum + s.course.credits);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddCourseSheet.show(context),
        icon: const Icon(Icons.add),
        label: Text(strings.addCourse),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.coursesTitle, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    strings.courseSummary(all.length, credits),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    onChanged: (value) => ref
                        .read(courseSearchQueryProvider.notifier)
                        .set(value),
                    decoration: InputDecoration(
                      hintText: strings.searchCoursesHint,
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const CourseFilterChips(),
                ],
              ),
            ),
            Expanded(child: _CourseList(isEmptySemester: all.isEmpty)),
          ],
        ),
      ),
    );
  }
}

class _CourseList extends ConsumerWidget {
  const _CourseList({required this.isEmptySemester});

  final bool isEmptySemester;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    final courses = ref.watch(coursesListProvider);

    return courses.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('$error')),
      data: (items) {
        if (items.isEmpty) {
          return EmptyState(
            icon: isEmptySemester ? Icons.menu_book_outlined : Icons.search_off,
            message:
                isEmptySemester ? strings.noCourses : strings.noSearchResults,
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            96,
          ),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) => CourseCard(summary: items[index]),
        );
      },
    );
  }
}
