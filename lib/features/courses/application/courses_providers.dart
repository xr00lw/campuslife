import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/course_repository.dart';
import '../../../data/repositories/semester_repository.dart';

final activeSemesterProvider = StreamProvider<Semester?>(
  (ref) => ref.watch(semesterRepositoryProvider).watchActive(),
);

/// Courses of the active semester (empty when there is none).
final coursesListProvider = StreamProvider<List<Course>>((ref) {
  final semester = ref.watch(activeSemesterProvider).valueOrNull;
  if (semester == null) return Stream.value(const <Course>[]);
  return ref.watch(courseRepositoryProvider).watchBySemester(semester.id);
});
