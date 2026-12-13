/// Route path constants.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const home = '/home';
  static const timetable = '/timetable';
  static const courses = '/courses';
  static const courseDetails = ':courseId';
  static const calendar = '/calendar';
  static const events = '/events';
  static const profile = '/profile';
  static const backup = 'backup';

  static String courseDetailsPath(int courseId) => '$courses/$courseId';
  static const backupPath = '$profile/$backup';
}
