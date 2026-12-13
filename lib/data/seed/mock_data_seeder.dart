import 'package:drift/drift.dart';

import '../../domain/enums/event_category.dart';
import '../../domain/enums/exam_type.dart';
import '../database/app_database.dart';

/// Fills an empty database with sample data matching the design mockups.
///
/// Dates are relative to "now" so deadlines and exams always look current.
/// To reseed, clear the app's data (or uninstall) and launch again.
class MockDataSeeder {
  MockDataSeeder(this._db, {DateTime Function()? clock})
      : _now = (clock ?? DateTime.now)();

  final AppDatabase _db;
  final DateTime _now;

  Future<void> seedIfEmpty() async {
    final existing = await _db.select(_db.semesters).get();
    if (existing.isNotEmpty) return;

    await _db.transaction(() async {
      await _seedArchivedSemesters();
      final semesterId = await _seedActiveSemester();
      final courseIds = await _seedCourses(semesterId);
      await _seedAssignments(courseIds);
      await _seedProjects(courseIds);
      await _seedExams(courseIds);
      await _seedEvents();
    });
  }

  /// [days] from today at [hour]:[minute] (default end of day).
  DateTime _at(int days, {int hour = 23, int minute = 59}) {
    return DateTime(_now.year, _now.month, _now.day + days, hour, minute);
  }

  Future<void> _seedArchivedSemesters() async {
    final archived = [
      ('نیم‌سال دوم ۱۴۰۴-۱۴۰۵', -260, -130, 18.20, 20),
      ('نیم‌سال اول ۱۴۰۴-۱۴۰۵', -440, -300, 17.90, 17),
    ];
    for (final (title, start, end, gpa, credits) in archived) {
      await _db.into(_db.semesters).insert(
            SemestersCompanion.insert(
              title: title,
              startDate: _at(start),
              endDate: _at(end),
              isArchived: const Value(true),
              gpa: Value(gpa),
              totalCredits: Value(credits),
            ),
          );
    }
  }

  Future<int> _seedActiveSemester() {
    final credits = _courses.fold<int>(0, (sum, c) => sum + c.credits);
    return _db.into(_db.semesters).insert(
          SemestersCompanion.insert(
            title: 'نیم‌سال اول ۱۴۰۵-۱۴۰۶',
            startDate: _at(-50),
            endDate: _at(60),
            gpa: const Value(18.45),
            totalCredits: Value(credits),
          ),
        );
  }

  /// Returns course ids keyed by course code.
  Future<Map<String, int>> _seedCourses(int semesterId) async {
    final ids = <String, int>{};
    for (final course in _courses) {
      final courseId = await _db.into(_db.courses).insert(
            CoursesCompanion.insert(
              semesterId: semesterId,
              title: course.title,
              code: course.code,
              instructor: course.instructor,
              credits: Value(course.credits),
              colorHex: course.colorHex,
              defaultRoom: Value(course.room),
            ),
          );
      ids[course.code] = courseId;

      for (final (day, start, end) in course.sessions) {
        await _db.into(_db.timetableSessions).insert(
              TimetableSessionsCompanion.insert(
                courseId: courseId,
                dayOfWeek: day,
                startTime: start,
                endTime: end,
                classroom: course.room,
              ),
            );
      }
    }
    return ids;
  }

  Future<void> _seedAssignments(Map<String, int> courseIds) async {
    // Extended: original deadline passed soon, extension still running.
    await _insertAssignment(
      courseId: courseIds['CE204']!,
      title: 'تمرین ۳: زمان‌بندی نرخ‌یکنواخت',
      description: 'تحلیل و شبیه‌سازی زمان‌بندی Rate Monotonic',
      original: _at(3),
      extended: _at(6),
      reason: 'هماهنگی با استاد جهت تکمیل پیاده‌سازی',
      checklist: [
        ('سوال ۱: محاسبه بهره‌وری پردازنده', true),
        ('سوال ۲: آزمون زمان‌بندی‌پذیری', true),
        ('سوال ۳: شبیه‌سازی RM', false),
      ],
    );
    // In progress.
    await _insertAssignment(
      courseId: courseIds['CE312']!,
      title: 'تمرین ۱: نمودار ER',
      description: 'طراحی نمودار موجودیت-رابطه برای سامانه کتابخانه',
      original: _at(5),
      checklist: [
        ('تعیین موجودیت‌ها', true),
        ('تعیین روابط', false),
      ],
    );
    // Not started.
    await _insertAssignment(
      courseId: courseIds['CE330']!,
      title: 'تمرین ۲: مسیریابی',
      description: 'شبیه‌سازی الگوریتم‌های مسیریابی',
      original: _at(9),
      checklist: [
        ('الگوریتم Dijkstra', false),
        ('الگوریتم Bellman-Ford', false),
      ],
    );
    // In progress: this very homework.
    await _insertAssignment(
      courseId: courseIds['CE420']!,
      title: 'تمرین ۲: پیاده‌سازی رابط CampusLife',
      description: 'پیاده‌سازی رابط کاربری اپلیکیشن بر اساس طرح Figma',
      original: _at(7),
      checklist: [
        ('تم و رنگ‌ها', true),
        ('صفحه خانه', true),
        ('صفحه دروس', false),
        ('تحویل APK', false),
      ],
    );
    // Completed.
    await _insertAssignment(
      courseId: courseIds['CE305']!,
      title: 'تمرین ۱: فرآیندها',
      original: _at(-4),
      completed: true,
      checklist: [('سوال ۱', true), ('سوال ۲', true)],
    );
  }

  Future<void> _insertAssignment({
    required int courseId,
    required String title,
    String? description,
    required DateTime original,
    DateTime? extended,
    String? reason,
    bool completed = false,
    List<(String, bool)> checklist = const [],
  }) async {
    final assignmentId = await _db.into(_db.assignments).insert(
          AssignmentsCompanion.insert(
            courseId: courseId,
            title: title,
            description: Value(description),
            originalDeadline: original,
            extendedDeadline: Value(extended),
            extensionReason: Value(reason),
            isCompleted: Value(completed),
          ),
        );
    for (var i = 0; i < checklist.length; i++) {
      final (itemTitle, isDone) = checklist[i];
      await _db.into(_db.checklistItems).insert(
            ChecklistItemsCompanion.insert(
              assignmentId: assignmentId,
              title: itemTitle,
              isDone: Value(isDone),
              sortOrder: Value(i),
            ),
          );
    }
  }

  Future<void> _seedProjects(Map<String, int> courseIds) async {
    await _insertProject(
      courseId: courseIds['CE204']!,
      title: 'پروژه: سامانه کنترل بی‌درنگ',
      description: 'طراحی و پیاده‌سازی یک سامانه کنترل با قیدهای زمانی',
      phases: [
        ('فاز ۱: طراحی وظایف', _at(11), false, ['تعیین دوره وظایف', 'تحلیل مهلت‌ها']),
        ('فاز ۲: پیاده‌سازی', _at(26), false, ['پیاده‌سازی زمان‌بند']),
      ],
    );
    await _insertProject(
      courseId: courseIds['CE420']!,
      title: 'پروژه: اپلیکیشن CampusLife',
      description: 'اپلیکیشن مدیریت تحصیلی با Flutter',
      phases: [
        ('فاز ۱: رابط کاربری', _at(14), false, ['تم و ناوبری', 'صفحات اصلی']),
        ('فاز ۲: دیتابیس و تحویل', _at(21), false, ['Drift', 'ساخت APK']),
      ],
    );
    await _insertProject(
      courseId: courseIds['CE305']!,
      title: 'پروژه: شبیه‌ساز زمان‌بندی',
      description: 'شبیه‌ساز زمان‌بندی پردازنده',
      phases: [
        ('فاز ۱: معماری پایه', _at(9), true, ['طراحی صف‌ها', 'ساخت شبیه‌ساز']),
        ('فاز ۲: الگوریتم‌ها', _at(24), false, ['Round Robin', 'Priority']),
      ],
    );
  }

  Future<void> _insertProject({
    required int courseId,
    required String title,
    required String description,
    required List<(String, DateTime, bool, List<String>)> phases,
  }) async {
    final projectId = await _db.into(_db.projects).insert(
          ProjectsCompanion.insert(
            courseId: courseId,
            title: title,
            description: Value(description),
          ),
        );
    for (var i = 0; i < phases.length; i++) {
      final (phaseTitle, deadline, completed, tasks) = phases[i];
      final phaseId = await _db.into(_db.projectPhases).insert(
            ProjectPhasesCompanion.insert(
              projectId: projectId,
              phaseNumber: i + 1,
              title: phaseTitle,
              deadline: deadline,
              isCompleted: Value(completed),
            ),
          );
      for (final task in tasks) {
        await _db.into(_db.projectTasks).insert(
              ProjectTasksCompanion.insert(
                phaseId: phaseId,
                title: task,
                isCompleted: Value(completed),
              ),
            );
      }
    }
  }

  Future<void> _seedExams(Map<String, int> courseIds) async {
    await _db.into(_db.exams).insert(
          ExamsCompanion.insert(
            courseId: courseIds['CE305']!,
            examType: ExamType.midterm.value,
            examDate: _at(5, hour: 10, minute: 0),
            classroom: 'تالار ۲',
            seatNumber: const Value('B-14'),
            topics: const Value(
              'مدیریت فرآیندها، الگوریتم‌های زمان‌بندی و همگام‌سازی',
            ),
            prepPercent: const Value(40),
          ),
        );
    await _db.into(_db.exams).insert(
          ExamsCompanion.insert(
            courseId: courseIds['CE204']!,
            examType: ExamType.quiz.value,
            examDate: _at(12, hour: 8, minute: 0),
            classroom: '۱۰۲ مهندسی',
            topics: const Value('زمان‌بندی نرخ‌یکنواخت'),
          ),
        );
  }

  Future<void> _seedEvents() async {
    final events = [
      ('کارگاه ورود به دنیای Flutter', EventCategory.workshop, 3, 16, 'سالن همایش'),
      ('جلسه گروه پروژه', EventCategory.personal, 2, 14, 'کتابخانه مرکزی'),
      ('مسابقه فوتسال دانشکده', EventCategory.sports, 6, 17, 'سالن ورزشی'),
      ('سمینار هوش مصنوعی', EventCategory.seminar, 8, 10, 'تالار ۱'),
    ];
    for (final (title, category, days, hour, location) in events) {
      await _db.into(_db.events).insert(
            EventsCompanion.insert(
              title: title,
              category: category.name,
              eventDate: _at(days, hour: hour, minute: 0),
              location: location,
              hasReminder: Value(category == EventCategory.personal),
            ),
          );
    }
  }
}

class _CourseSeed {
  const _CourseSeed({
    required this.title,
    required this.code,
    required this.instructor,
    required this.credits,
    required this.colorHex,
    required this.room,
    required this.sessions,
  });

  final String title;
  final String code;
  final String instructor;
  final int credits;
  final String colorHex;
  final String room;

  /// (dayOfWeek 1=Sat..7=Fri, start, end)
  final List<(int, String, String)> sessions;
}

const _courses = [
  _CourseSeed(
    title: 'سیستم‌های بی‌درنگ',
    code: 'CE204',
    instructor: 'دکتر محمدی',
    credits: 3,
    colorHex: '#2563EB',
    room: '۱۰۲ مهندسی',
    sessions: [(1, '08:00', '10:00'), (3, '08:00', '10:00')],
  ),
  _CourseSeed(
    title: 'سیستم‌های عامل',
    code: 'CE305',
    instructor: 'دکتر حسینی',
    credits: 3,
    colorHex: '#0D9488',
    room: '۲۰۴ مهندسی',
    sessions: [(3, '13:30', '15:30'), (5, '13:30', '15:30')],
  ),
  _CourseSeed(
    title: 'پایگاه داده',
    code: 'CE312',
    instructor: 'دکتر کریمی',
    credits: 3,
    colorHex: '#7C3AED',
    room: '۱۱۰ مهندسی',
    sessions: [(2, '10:00', '12:00'), (4, '10:00', '12:00')],
  ),
  _CourseSeed(
    title: 'شبکه‌های کامپیوتری',
    code: 'CE330',
    instructor: 'مهندس اکبری',
    credits: 3,
    colorHex: '#D97706',
    room: '۳۰۱ مهندسی',
    sessions: [(4, '14:00', '16:00')],
  ),
  _CourseSeed(
    title: 'برنامه‌سازی موبایل',
    code: 'CE420',
    instructor: 'دکتر احمدی',
    credits: 3,
    colorHex: '#0EA5E9',
    room: '۲۱۰ مهندسی',
    sessions: [(1, '10:00', '12:00'), (3, '10:00', '12:00')],
  ),
  _CourseSeed(
    title: 'پروژه نهایی',
    code: 'CE499',
    instructor: 'دکتر رضایی',
    credits: 3,
    colorHex: '#DB2777',
    room: 'آزمایشگاه ۳',
    sessions: [(6, '09:00', '11:00')],
  ),
];
