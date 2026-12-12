import 'package:flutter/material.dart';

/// Minimal Persian/English string table.
///
/// Kept as plain getters so screens stay readable without code generation.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static AppStrings of(BuildContext context) =>
      AppStrings(Localizations.localeOf(context));

  bool get isPersian => locale.languageCode == 'fa';

  String _t(String fa, String en) => isPersian ? fa : en;

  // Bottom navigation
  String get navHome => _t('خانه', 'Home');
  String get navTimetable => _t('برنامه', 'Schedule');
  String get navCourses => _t('دروس', 'Courses');
  String get navCalendar => _t('تقویم', 'Calendar');
  String get navProfile => _t('پروفایل', 'Profile');

  // Screen titles
  String get courseDetails => _t('جزئیات درس', 'Course details');
  String get events => _t('رویدادها', 'Events');

  // Empty states
  String get noCourses => _t(
        'هنوز درسی برای این نیم‌سال تعریف نشده است',
        'No courses have been added for this semester yet',
      );
  String get noClassesToday => _t(
        'امروز هیچ کلاسی در برنامه هفتگی شما ثبت نشده است',
        'You have no classes scheduled today',
      );
  String get comingSoon => _t('به‌زودی', 'Coming soon');
}
