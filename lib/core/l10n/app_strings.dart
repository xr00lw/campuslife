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

  // Onboarding
  String get onboardingDescription => _t(
        'کلاس‌ها، تکالیف، پروژه‌ها و امتحانات خود را بدون نیاز به اینترنت مدیریت کنید.',
        'Manage your classes, assignments, projects and exams without internet.',
      );
  String get getStarted => _t('شروع', 'Get started');
  String get skipSetup => _t('ورود بدون تنظیمات', 'Continue without setup');
  String get setupTitle => _t('زبان و پوسته', 'Language & theme');
  String get setupSubtitle =>
      _t('زبان و ظاهر برنامه را انتخاب کنید.', 'Choose the app language and look.');
  String get startUsing => _t('شروع استفاده', 'Start using the app');

  // Lock and security
  String get lockTitle => _t('ورود به کمپس‌لایف', 'Sign in to CampusLife');
  String get lockSubtitle =>
      _t('پین ۴ رقمی را وارد کنید', 'Enter your 4-digit PIN');
  String get wrongPin => _t('پین اشتباه است', 'Incorrect PIN');
  String get fingerprintLogin =>
      _t('ورود با اثر انگشت', 'Sign in with fingerprint');
  String get biometricReason => _t(
        'برای ورود به کمپس‌لایف هویت خود را تایید کنید',
        'Verify your identity to open CampusLife',
      );
  String get security => _t('امنیت و ورود', 'Security & sign-in');
  String get pinLogin => _t('ورود با پین', 'PIN sign-in');
  String get on => _t('فعال', 'On');
  String get off => _t('غیرفعال', 'Off');
  String get setPinTitle => _t('تنظیم پین', 'Set a PIN');
  String get enterNewPin => _t('پین جدید را وارد کنید', 'Enter a new PIN');
  String get confirmPin => _t('پین را دوباره وارد کنید', 'Re-enter the PIN');
  String get pinMismatch => _t('پین‌ها یکسان نیستند', 'PINs do not match');
  String get disablePinTitle => _t('غیرفعال‌سازی پین', 'Turn off PIN');
  String get disablePinBody =>
      _t('برای ادامه پین فعلی را وارد کنید', 'Enter your current PIN to continue');
  String get biometricUnavailable => _t(
        'اثر انگشت در این دستگاه در دسترس نیست',
        "Fingerprint isn't available on this device",
      );
  String get biometricNeedsPin =>
      _t('ابتدا ورود با پین را فعال کنید', 'Turn on PIN sign-in first');

  // Notifications
  String get notificationsTitle =>
      _t('یادآورها و اعلان‌ها', 'Reminders & notifications');
  String get notificationsSubtitle =>
      _t('اعلان‌های محلی', 'Local notifications');
  String get noNotifications =>
      _t('اعلان جدیدی وجود ندارد', 'No notifications right now');
  String get classSoon => _t('کلاس به‌زودی شروع می‌شود', 'Class starting soon');
  String get deadlineReminder =>
      _t('مهلت تحویل نزدیک است', 'Deadline approaching');
  String get examReminder => _t('یادآور آزمون', 'Exam reminder');
  String get eventReminder => _t('یادآور رویداد', 'Event reminder');
  String get backupDone => _t('پشتیبان‌گیری موفق', 'Backup successful');
  String get backupDoneBody =>
      _t('فایل پشتیبان در دستگاه ذخیره شد', 'Backup file saved on the device');

  /// Relative time: "in 15 min", "tomorrow", "yesterday"...
  String whenLabel(DateTime time) {
    final now = DateTime.now();
    if (time.isBefore(now)) {
      final days = DateUtils.dateOnly(now).difference(DateUtils.dateOnly(time)).inDays;
      if (days == 0) return _t('امروز', 'Today');
      if (days == 1) return _t('دیروز', 'Yesterday');
      return _t('${_n(days)} روز پیش', '$days days ago');
    }
    final minutes = time.difference(now).inMinutes;
    if (minutes < 60) {
      return _t('${_n(minutes)} دقیقه دیگر', 'in $minutes min');
    }
    final days = DateUtils.dateOnly(time).difference(DateUtils.dateOnly(now)).inDays;
    return _daysLeft(days);
  }

  // Search
  String get searchTitle => _t('جستجوی سراسری', 'Global search');
  String get searchSubtitle =>
      _t('دروس، تمارین و آزمون‌ها', 'Courses, assignments and exams');
  String get searchHint => _t('جستجو...', 'Search...');
  String get searchPrompt =>
      _t('عبارتی برای جستجو وارد کنید', 'Type something to search');
  String get search => _t('جستجو', 'Search');
  String get tagAssignment => _t('تمرین', 'Assignment');
  String get tagCourse => _t('درس', 'Course');
  String get tagProject => _t('پروژه', 'Project');
  String get tagExam => _t('آزمون', 'Exam');
  String get tagEvent => _t('رویداد', 'Event');

  // Semesters
  String get semestersTitle => _t('مدیریت نیم‌سال‌ها', 'Semesters');
  String get semestersSubtitle => _t('آرشیو و ترم جدید', 'Archive and new term');
  String get currentTerm => _t('ترم جاری', 'Current');
  String get endSemester => _t('اتمام نیم‌سال', 'End semester');
  String get previousTerms => _t('ترم‌های پیشین', 'Previous terms');
  String get noPreviousTerms =>
      _t('ترم پیشینی وجود ندارد', 'No previous terms yet');
  String get createSemester => _t('ایجاد نیم‌سال جدید', 'Create new semester');
  String get noActiveSemester =>
      _t('نیم‌سال فعالی وجود ندارد', 'There is no active semester');
  String get archiveTitle =>
      _t('اتمام نیم‌سال جاری؟', 'End the current semester?');
  String get archiveBody => _t(
        'دروس و نمرات این ترم در حافظه دستگاه آرشیو شده و ترم جدید آغاز می‌شود.',
        "This term's courses and grades are archived on the device and a new term starts.",
      );
  String get archiveConfirm => _t('آرشیو و شروع', 'Archive & start');
  String semesterStats(double? gpa, int credits) => _t(
        'معدل ${gpaValue(gpa)} • ${_n(credits)} واحد',
        'GPA ${gpaValue(gpa)} • $credits credits',
      );
  String get semesterTitleField => _t('عنوان نیم‌سال', 'Semester title');
  String get startDateField => _t('تاریخ شروع', 'Start date');
  String get endDateField => _t('تاریخ پایان', 'End date');
  String get semesterTitleRequired =>
      _t('عنوان نیم‌سال را وارد کنید', 'Enter a semester title');
  String get semesterDatesError => _t(
        'تاریخ پایان باید بعد از تاریخ شروع باشد',
        'The end date must be after the start date',
      );

  // Add forms
  String get addCourse => _t('افزودن درس جدید', 'Add a new course');
  String get courseNameField => _t('نام درس', 'Course name');
  String get courseCodeField => _t('کد درس', 'Course code');
  String get instructorField => _t('نام استاد', 'Instructor');
  String get courseColorField => _t('رنگ درس', 'Course color');
  String get roomOptionalField =>
      _t('کلاس پیش‌فرض (اختیاری)', 'Default room (optional)');
  String get missingCourseFields => _t(
        'نام درس، کد و استاد را وارد کنید',
        'Enter the course name, code and instructor',
      );
  String get addAssignment => _t('افزودن تمرین جدید', 'Add a new assignment');
  String get assignmentTitleField => _t('عنوان تمرین', 'Assignment title');
  String get descriptionOptionalField =>
      _t('توضیحات (اختیاری)', 'Description (optional)');
  String get deadlineField => _t('مهلت تحویل', 'Deadline');
  String get questionsField => _t('سوالات', 'Questions');
  String get addQuestion => _t('افزودن سوال', 'Add a question');
  String questionHint(int number) =>
      _t('سوال ${_n(number)}', 'Question $number');
  String get titleRequired => _t('عنوان را وارد کنید', 'Enter a title');
  String get addProject => _t('افزودن پروژه جدید', 'Add a new project');
  String get projectTitleField => _t('عنوان پروژه', 'Project title');
  String get phasesField => _t('فازها', 'Phases');
  String get addPhase => _t('افزودن فاز', 'Add a phase');
  String phaseHint(int number) => _t('عنوان فاز ${_n(number)}', 'Phase $number title');
  String get phaseTasksField =>
      _t('وظایف (هر خط یک وظیفه)', 'Tasks (one per line)');
  String get phaseDeadlineField => _t('مهلت فاز', 'Phase deadline');
  String get addExam => _t('افزودن آزمون جدید', 'Add a new exam');
  String get examTypeField => _t('نوع آزمون', 'Exam type');
  String get seatOptionalField =>
      _t('شماره صندلی (اختیاری)', 'Seat number (optional)');
  String get topicsOptionalField => _t('سرفصل‌ها (اختیاری)', 'Topics (optional)');
  String get examRoomRequired =>
      _t('محل برگزاری را وارد کنید', 'Enter the exam location');
  String deleteConfirmBody(String name) =>
      _t('«$name» حذف شود؟', 'Delete "$name"?');

  // Restore
  String get restoreTitle => _t('بازیابی اطلاعات', 'Restore data');
  String get restoreButton => _t('انتخاب فایل JSON', 'Choose JSON file');
  String get restoreConfirmTitle => _t('بازیابی اطلاعات؟', 'Restore data?');
  String get restoreConfirmBody => _t(
        'تمام اطلاعات فعلی با محتوای فایل جایگزین می‌شود.',
        "All current data will be replaced by the file's contents.",
      );
  String get restoreConfirm => _t('بازیابی', 'Restore');
  String get restoreDone =>
      _t('اطلاعات با موفقیت بازیابی شد', 'Data restored successfully');
  String get restoreFailed =>
      _t('فایل پشتیبان معتبر نیست', 'This is not a valid backup file');

  // Profile
  String get editNameTitle => _t('نام دانشجو', 'Student name');
}
