import '../database/app_database.dart';

/// A weekly timetable session joined with its course.
class ClassSession {
  const ClassSession({required this.session, required this.course});

  final TimetableSession session;
  final Course course;
}
