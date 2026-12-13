import 'package:flutter/material.dart';

import '../../domain/enums/exam_type.dart';
import '../utils/persian_digits.dart';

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

  /// Number with digits matching the active language.
  String _n(Object value) => localizedDigits(value, persian: isPersian);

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

  // Home
  String greeting(String name) => _t('سلام، $name', 'Welcome, $name');
  String get statPendingTasks => _t('تمرین‌های فعال', 'Pending Tasks');
  String get statActiveCredits => _t('واحدهای جاری', 'Active Credits');
  String get statGpa => _t('معدل کل', 'Cumulative GPA');
  String taskCount(int count) => _t('${_n(count)} تمرین', '$count Tasks');
  String creditCount(int count) => _t('${_n(count)} واحد', '$count Cr');
  String gpaValue(double? gpa) =>
      gpa == null ? '—' : _n(gpa.toStringAsFixed(2));
  String get todayClasses => _t('کلاس‌های امروز', "Today's Timetable");
  String get viewSchedule => _t('مشاهده برنامه', 'Full Schedule');
  String get deadlines => _t('مهلت‌ها و تکالیف', 'Deadlines');
  String get allTasks => _t('همه تکالیف', 'All tasks');
  String get nextExam => _t('آزمون پیش رو', 'Next exam');

  // Classes, assignments and exams
  String classroom(String room) => _t('کلاس $room', 'Room $room');
  String time(String value) => _n(value);
  String extendedUntil(String date) => _t('تمدید تا $date', 'Extended to $date');
  String get overdue => _t('مهلت گذشته', 'Overdue');
  String progress(int done, int total) =>
      _t('پیشرفت: ${_n(done)} از ${_n(total)}', 'Progress: $done of $total');
  String dueLine(String date, int daysLeft) =>
      _t('مهلت: $date • ${_daysLeft(daysLeft)}', 'Due: $date • ${_daysLeft(daysLeft)}');

  String _daysLeft(int days) {
    if (days == 0) return _t('امروز', 'today');
    if (days < 0) return _t('${_n(-days)} روز گذشته', '${-days} days overdue');
    return _t('${_n(days)} روز مانده', '$days days left');
  }

  String examTitle(ExamType type, String course) {
    final label = switch (type) {
      ExamType.midterm => _t('میان‌ترم', 'Midterm'),
      ExamType.finalExam => _t('پایان‌ترم', 'Final'),
      ExamType.quiz => _t('کوئیز', 'Quiz'),
    };
    return _t('$label $course', '$label: $course');
  }

  String examLine(String date, String room, int daysLeft) =>
      '$date • $room • ${_daysLeft(daysLeft)}';

  // Courses
  String get coursesTitle => _t('دروس تحصیلی', 'Academic Courses');
  String courseSummary(int courses, int credits) => _t(
        '${_n(courses)} درس • ${_n(credits)} واحد',
        '$courses courses • $credits credits',
      );
  String get searchCoursesHint => _t('جستجوی درس...', 'Search courses...');
  String get filterAll => _t('همه', 'All');
  String get filterSatMon => _t('شنبه/دوشنبه', 'Sat/Mon');
  String get filterWithProject => _t('دارای پروژه', 'With project');
  String get noSearchResults => _t(
        'موردی مطابق با عبارت جستجو شده پیدا نشد',
        'Nothing matches your search',
      );
  String activityLine(int assignments, int projects) => _t(
        '${_n(assignments)} تمرین • ${_n(projects)} پروژه',
        '$assignments Tasks • $projects Projects',
      );

  static const _daysFa = [
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
  ];
  static const _daysEn = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  /// Name of [dayOfWeek] (1 = Saturday ... 7 = Friday).
  String dayName(int dayOfWeek) =>
      (isPersian ? _daysFa : _daysEn)[dayOfWeek - 1];

  /// e.g. "شنبه و دوشنبه ۰۸:۰۰" or "Sat & Mon 08:00".
  String scheduleLine(List<int> days, String startTime) {
    final joiner = _t(' و ', ' & ');
    final names = days.map(dayName).join(joiner);
    return '$names ${time(startTime)}';
  }
}
