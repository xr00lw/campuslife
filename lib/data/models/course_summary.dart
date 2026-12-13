import '../database/app_database.dart';

/// A course with its weekly sessions and activity counts.
class CourseSummary {
  const CourseSummary({
    required this.course,
    required this.sessions,
    required this.pendingAssignments,
    required this.projectCount,
  });

  final Course course;

  /// Sorted by day of week, then start time.
  final List<TimetableSession> sessions;
  final int pendingAssignments;
  final int projectCount;

  /// Case-insensitive match on title, code and instructor.
  /// An empty [query] matches everything.
  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return course.title.toLowerCase().contains(normalized) ||
        course.code.toLowerCase().contains(normalized) ||
        course.instructor.toLowerCase().contains(normalized);
  }
}
