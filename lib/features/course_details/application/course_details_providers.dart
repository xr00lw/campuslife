import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../data/models/assignment_item.dart';
import '../../../data/models/exam_item.dart';
import '../../../data/models/project_item.dart';
import '../../../data/repositories/assignment_repository.dart';
import '../../../data/repositories/course_repository.dart';
import '../../../data/repositories/exam_repository.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../data/repositories/timetable_repository.dart';

/// Per-course data for the course details tabs, keyed by course id.

final courseProvider = StreamProvider.family<Course?, int>(
  (ref, courseId) => ref.watch(courseRepositoryProvider).watchById(courseId),
);

final courseSessionsProvider =
    StreamProvider.family<List<TimetableSession>, int>(
  (ref, courseId) =>
      ref.watch(timetableRepositoryProvider).watchForCourse(courseId),
);

final courseAssignmentsProvider =
    StreamProvider.family<List<AssignmentItem>, int>(
  (ref, courseId) =>
      ref.watch(assignmentRepositoryProvider).watchByCourse(courseId),
);

final courseProjectsProvider = StreamProvider.family<List<ProjectItem>, int>(
  (ref, courseId) =>
      ref.watch(projectRepositoryProvider).watchByCourse(courseId),
);

final courseExamsProvider = StreamProvider.family<List<ExamItem>, int>(
  (ref, courseId) => ref.watch(examRepositoryProvider).watchByCourse(courseId),
);
