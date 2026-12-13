import '../../../data/models/course_summary.dart';

/// Filter chips on the courses screen.
enum CourseFilter {
  all,
  satMon,
  withProject;

  bool matches(CourseSummary summary) {
    return switch (this) {
      CourseFilter.all => true,
      CourseFilter.satMon => summary.sessions.any(
          (session) => session.dayOfWeek == 1 || session.dayOfWeek == 3,
        ),
      CourseFilter.withProject => summary.projectCount > 0,
    };
  }
}
