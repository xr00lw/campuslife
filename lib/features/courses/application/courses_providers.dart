import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/course_summary.dart';
import '../../../data/repositories/course_repository.dart';
import '../../../data/repositories/semester_repository.dart';
import 'course_filter.dart';

class CourseSearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query;
}

class CourseFilterSelection extends Notifier<CourseFilter> {
  @override
  CourseFilter build() => CourseFilter.all;

  void select(CourseFilter filter) => state = filter;
}

final courseSearchQueryProvider =
    NotifierProvider<CourseSearchQuery, String>(CourseSearchQuery.new);

final courseFilterProvider =
    NotifierProvider<CourseFilterSelection, CourseFilter>(
  CourseFilterSelection.new,
);

/// Every course of the active semester, before search and filters.
final courseSummariesProvider = StreamProvider<List<CourseSummary>>((ref) {
  final semester = ref.watch(activeSemesterProvider).valueOrNull;
  if (semester == null) return Stream.value(const <CourseSummary>[]);
  return ref.watch(courseRepositoryProvider).watchSummaries(semester.id);
});

/// Courses after applying the search text and the selected filter chip.
final coursesListProvider = Provider<AsyncValue<List<CourseSummary>>>((ref) {
  final query = ref.watch(courseSearchQueryProvider);
  final filter = ref.watch(courseFilterProvider);
  return ref.watch(courseSummariesProvider).whenData(
        (all) => [
          for (final summary in all)
            if (filter.matches(summary) && summary.matchesQuery(query)) summary,
        ],
      );
});
