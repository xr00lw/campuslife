import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../data/database/app_database.dart';
import '../../../shared/widgets/empty_state.dart';
import '../application/course_details_providers.dart';
import 'tabs/assignments_tab.dart';
import 'tabs/exams_tab.dart';
import 'tabs/overview_tab.dart';
import 'tabs/projects_tab.dart';

/// Course page with Overview, Assignments, Projects and Exams tabs.
class CourseDetailsScreen extends ConsumerWidget {
  const CourseDetailsScreen({super.key, required this.courseId});

  final int courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseProvider(courseId));

    return course.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(body: Center(child: Text('$error'))),
      data: (course) => course == null
          ? Scaffold(
              appBar: AppBar(),
              body: EmptyState(
                icon: Icons.menu_book_outlined,
                message: AppStrings.of(context).courseNotFound,
              ),
            )
          : _CourseDetailsView(course: course),
    );
  }
}

class _CourseDetailsView extends StatelessWidget {
  const _CourseDetailsView({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(course.title, style: theme.textTheme.titleLarge),
              Text(
                strings.courseSubtitle(course.code, course.instructor),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: strings.tabOverview),
              Tab(text: strings.tabAssignments),
              Tab(text: strings.tabProjects),
              Tab(text: strings.tabExams),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            OverviewTab(course: course),
            AssignmentsTab(courseId: course.id),
            ProjectsTab(courseId: course.id),
            ExamsTab(courseId: course.id),
          ],
        ),
      ),
    );
  }
}
