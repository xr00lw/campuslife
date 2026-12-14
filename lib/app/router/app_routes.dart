/// Route path constants.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const lock = '/lock';
  static const home = '/home';
  static const timetable = '/timetable';
  static const courses = '/courses';
  static const courseDetails = ':courseId';
  static const calendar = '/calendar';
  static const events = '/events';
  static const notifications = '/notifications';
  static const search = '/search';
  static const profile = '/profile';
  static const backup = 'backup';
  static const semesters = 'semesters';
  static const pinSetup = 'pin';

  static String courseDetailsPath(int courseId) => '$courses/$courseId';
  static const backupPath = '$profile/$backup';
  static const semestersPath = '$profile/$semesters';
  static const pinSetupPath = '$profile/$pinSetup';
}
