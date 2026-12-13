import 'package:flutter/material.dart';

import '../../domain/enums/assignment_status.dart';
import '../../domain/enums/event_category.dart';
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

  String examTypeLabel(ExamType type) {
    return switch (type) {
      ExamType.midterm => _t('میان‌ترم', 'Midterm'),
      ExamType.finalExam => _t('پایان‌ترم', 'Final'),
      ExamType.quiz => _t('کوئیز', 'Quiz'),
    };
  }

  String examTitle(ExamType type, String course) {
    final label = examTypeLabel(type);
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

  // Course details
  String courseSubtitle(String code, String instructor) =>
      '${_t('کد درس', 'Code')} $code • $instructor';
  String get tabOverview => _t('نمای کلی', 'Overview');
  String get tabAssignments => _t('تمرین‌ها', 'Assignments');
  String get tabProjects => _t('پروژه‌ها', 'Projects');
  String get tabExams => _t('آزمون‌ها', 'Exams');
  String get instructorLabel => _t('استاد', 'Instructor');
  String get creditsLabel => _t('تعداد واحد', 'Credits');
  String get defaultRoomLabel => _t('کلاس پیش‌فرض', 'Default room');
  String get weeklySessions => _t('جلسات هفتگی', 'Weekly sessions');
  String get noSessions => _t('جلسه‌ای ثبت نشده است', 'No sessions yet');
  String get noAssignments =>
      _t('تمرینی برای این درس ثبت نشده است', 'No assignments for this course');
  String get noProjects =>
      _t('پروژه‌ای برای این درس ثبت نشده است', 'No projects for this course');
  String get noExams =>
      _t('آزمونی برای این درس ثبت نشده است', 'No exams for this course');
  String get courseNotFound => _t('درس پیدا نشد', 'Course not found');

  String statusLabel(AssignmentStatus status) {
    return switch (status) {
      AssignmentStatus.notStarted => _t('شروع نشده', 'Not started'),
      AssignmentStatus.inProgress => _t('در دست اقدام', 'In progress'),
      AssignmentStatus.completed => _t('تکمیل شده', 'Completed'),
      AssignmentStatus.overdue => _t('مهلت گذشته', 'Overdue'),
      AssignmentStatus.extended => _t('تمدید شده', 'Extended'),
    };
  }

  String checklistTitle(int done, int total) => _t(
        'چک‌لیست سوالات (${_n(done)} از ${_n(total)}):',
        'Checklist ($done of $total):',
      );
  String originalDeadline(String date) =>
      _t('مهلت رسمی: $date', 'Original deadline: $date');
  String newDeadline(String date, int daysLeft) => _t(
        'مهلت جدید: $date • ${_daysLeft(daysLeft)}',
        'New deadline: $date • ${_daysLeft(daysLeft)}',
      );
  String get extendDeadline => _t('تمدید مهلت', 'Extend deadline');
  String get markSubmitted => _t('ثبت تحویل', 'Mark submitted');
  String get undoSubmission => _t('لغو تحویل', 'Undo submission');

  // Extend deadline sheet
  String get extendSheetTitle => _t('تمدید مهلت تحویل', 'Extend deadline');
  String get newDeadlineField => _t('مهلت جدید', 'New deadline');
  String get reasonField => _t('توضیحات', 'Notes');
  String get reasonHint =>
      _t('دلیل تمدید (اختیاری)', 'Reason for the extension (optional)');
  String get submitExtension => _t('ثبت تمدید', 'Save extension');
  String get extensionError => _t(
        'تاریخ جدید باید بعد از مهلت فعلی باشد',
        'The new date must be after the current deadline',
      );
  String extensionDone(String date) => _t(
        'تمرین با موفقیت تا $date تمدید گردید',
        'Deadline extended to $date',
      );
  String get cancel => _t('انصراف', 'Cancel');
  String get confirm => _t('تایید', 'OK');
  String get year => _t('سال', 'Year');
  String get month => _t('ماه', 'Month');
  String get day => _t('روز', 'Day');

  // Projects and exams
  String phaseDeadline(String date) => _t('مهلت: $date', 'Due: $date');
  String tasksProgress(int done, int total) => _t(
        '${_n(done)} از ${_n(total)} وظیفه',
        '$done of $total tasks',
      );
  String examSeat(String seat) => _t('صندلی $seat', 'Seat $seat');
  String get examTopics => _t('سرفصل‌ها', 'Topics');
  String prepPercent(int percent) =>
      _t('آمادگی: ${_n(percent)}٪', 'Preparation: $percent%');
  String get examHeld => _t('برگزار شد', 'Held');
  String daysLeftLabel(int days) => _daysLeft(days);

  // Timetable
  String get timetableTitle => _t('برنامه هفتگی', 'Weekly Timetable');
  String get addClass => _t('افزودن کلاس', 'Add class');
  String get addClassTitle => _t('افزودن کلاس جدید', 'Add a class');
  String get noClassesOnDay =>
      _t('کلاسی در این روز ثبت نشده است', 'No classes on this day');
  String get conflict => _t('تداخل', 'Conflict');
  String nowMarker(String time) => _t('اکنون • ${_n(time)}', 'Now • $time');
  String timeRange(String start, String end) =>
      '${time(start)} - ${time(end)}';
  String get courseField => _t('درس', 'Course');
  String get dayField => _t('روز', 'Day');
  String get startTimeField => _t('ساعت شروع', 'Start time');
  String get endTimeField => _t('ساعت پایان', 'End time');
  String get classroomField => _t('کلاس', 'Room');
  String get save => _t('ذخیره', 'Save');
  String get invalidTimeRange => _t(
        'ساعت پایان باید بعد از ساعت شروع باشد',
        'End time must be after start time',
      );
  String get missingFields =>
      _t('درس و کلاس را مشخص کنید', 'Choose a course and enter a room');

  // Splash
  String get appName => _t('کمپس‌لایف', 'CampusLife');
  String get appTagline =>
      _t('مدیریت آفلاین زندگی دانشگاهی', 'Offline student companion');
  String get loading => _t('در حال بارگذاری...', 'Loading...');

  // Calendar
  String get calendarTitle => _t('تقویم دانشگاهی', 'University Calendar');
  String eventsOnDay(String date) => _t('رویدادهای $date', 'Events on $date');
  String get noEntriesOnDay =>
      _t('رویدادی در این روز ثبت نشده است', 'Nothing scheduled on this day');
  String deadlineEntry(String title) => _t('مهلت $title', 'Due: $title');
  String get previousMonth => _t('ماه قبل', 'Previous month');
  String get nextMonth => _t('ماه بعد', 'Next month');

  // Events
  String get noEvents => _t('رویدادی ثبت نشده است', 'No events yet');
  String get addEvent => _t('افزودن رویداد', 'Add event');
  String get addEventTitle => _t('ثبت رویداد جدید', 'New event');
  String get eventTitleField => _t('عنوان رویداد', 'Event title');
  String get categoryField => _t('دسته‌بندی', 'Category');
  String get dateField => _t('تاریخ', 'Date');
  String get timeField => _t('ساعت', 'Time');
  String get locationField => _t('مکان', 'Location');
  String get organizerField => _t('برگزارکننده (اختیاری)', 'Organizer (optional)');
  String get reminderField => _t('یادآوری', 'Reminder');
  String get missingEventFields =>
      _t('عنوان و مکان را وارد کنید', 'Enter a title and a location');
  String get deleteEventTitle => _t('حذف رویداد', 'Delete event');
  String deleteEventBody(String title) => _t(
        'رویداد «$title» حذف شود؟',
        'Delete "$title"?',
      );
  String get delete => _t('حذف', 'Delete');

  String eventCategoryLabel(EventCategory category) {
    return switch (category) {
      EventCategory.academic => _t('دانشگاهی', 'Academic'),
      EventCategory.workshop => _t('کارگاه', 'Workshop'),
      EventCategory.seminar => _t('سمینار', 'Seminar'),
      EventCategory.cultural => _t('فرهنگی', 'Cultural'),
      EventCategory.sports => _t('ورزشی', 'Sports'),
      EventCategory.personal => _t('شخصی', 'Personal'),
      EventCategory.other => _t('سایر', 'Other'),
    };
  }

  // Profile and settings
  String get profileTitle => _t('پروفایل دانشجو', 'Student Profile');
  String get profileSubtitle =>
      _t('حساب کاربری و تنظیمات', 'Account and settings');
  String studentNumber(String id) =>
      _t('شماره دانشجویی: ${_n(id)}', 'Student ID: $id');
  String studentLine(String major, double? gpa) =>
      '$major • ${_t('معدل', 'GPA')} ${gpaValue(gpa)}';
  String get appearance => _t('پوسته ظاهری', 'Appearance');
  String get themeLight => _t('روشن', 'Light');
  String get themeDark => _t('تاریک', 'Dark');
  String get themeSystem => _t('سیستم', 'System');
  String get languageAndCalendar => _t('زبان و تقویم', 'Language & calendar');
  String get languagePersian => 'فارسی';
  String get languageEnglish => 'English';
  String get backupRowTitle => _t('پشتیبان‌گیری', 'Backup');
  String get backupRowSubtitle => _t('خروجی JSON از داده‌ها', 'Export your data as JSON');

  // Backup
  String get backupTitle => _t('مدیریت داده‌ها', 'Data management');
  String get backupSubtitle => _t('ذخیره‌سازی آفلاین', 'Offline storage');
  String get privacyTitle => _t('حریم خصوصی محلی', 'Local privacy');
  String get privacyBody => _t(
        'تمام داده‌ها روی گوشی شما ذخیره می‌شوند و به هیچ سروری ارسال نمی‌شوند.',
        'All data stays on your phone and is never sent to a server.',
      );
  String get storageStatus => _t('وضعیت حافظه', 'Storage');
  String storageSummary(int courses, int assignments) => _t(
        '${_n(courses)} درس • ${_n(assignments)} تمرین',
        '$courses courses • $assignments assignments',
      );
  String get exportTitle => _t('خروجی پشتیبان', 'Backup export');
  String get exportButton => _t('دریافت فایل JSON', 'Export JSON file');
  String get exportFailed =>
      _t('تهیه فایل پشتیبان ناموفق بود', 'Could not create the backup');
}
