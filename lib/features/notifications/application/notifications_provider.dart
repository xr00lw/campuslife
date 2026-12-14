import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/settings_providers.dart';
import '../../../domain/enums/exam_type.dart';
import '../../calendar/application/calendar_entry.dart';
import '../../calendar/application/calendar_providers.dart';

enum NotificationKind { classSoon, deadline, exam, event, backup }

/// One in-app reminder.
class NotificationItem {
  const NotificationItem({
    required this.kind,
    required this.time,
    this.subject = '',
    this.detail,
    this.examType,
  });

  final NotificationKind kind;

  /// When it happens (or happened, for backups).
  final DateTime time;

  /// Class, assignment, exam or event name.
  final String subject;

  /// Room or course.
  final String? detail;
  final ExamType? examType;
}

/// Upcoming classes, deadlines, exams and reminders, soonest first, with the
/// last backup at the end.
final notificationsProvider = Provider<List<NotificationItem>>((ref) {
  final data = ref.watch(calendarDataProvider);
  final lastBackup = ref.watch(lastBackupProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final upcoming = <NotificationItem>[
    // Classes starting within the next hour.
    for (final entry in data.entriesOn(today))
      if (entry.type == CalendarEntryType.classSession &&
          entry.time.isAfter(now) &&
          entry.time.difference(now) <= const Duration(hours: 1))
        NotificationItem(
          kind: NotificationKind.classSoon,
          time: entry.time,
          subject: entry.title,
          detail: entry.subtitle,
        ),
    // Deadlines within three days.
    for (final item in data.assignments)
      if (!item.assignment.isCompleted &&
          item.effectiveDeadline.isAfter(now) &&
          item.effectiveDeadline.difference(now) <= const Duration(days: 3))
        NotificationItem(
          kind: NotificationKind.deadline,
          time: item.effectiveDeadline,
          subject: item.assignment.title,
          detail: item.course.title,
        ),
    // Exams within a week.
    for (final item in data.exams)
      if (item.exam.examDate.isAfter(now) &&
          item.exam.examDate.difference(now) <= const Duration(days: 7))
        NotificationItem(
          kind: NotificationKind.exam,
          time: item.exam.examDate,
          subject: item.course.title,
          detail: item.exam.classroom,
          examType: item.type,
        ),
    // Events with a reminder, within three days.
    for (final event in data.events)
      if (event.hasReminder &&
          event.eventDate.isAfter(now) &&
          event.eventDate.difference(now) <= const Duration(days: 3))
        NotificationItem(
          kind: NotificationKind.event,
          time: event.eventDate,
          subject: event.title,
          detail: event.location,
        ),
  ]..sort((a, b) => a.time.compareTo(b.time));

  return [
    ...upcoming,
    if (lastBackup != null)
      NotificationItem(kind: NotificationKind.backup, time: lastBackup),
  ];
});
