import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'local_notification_service.dart';

/// Rebuilds scheduled reminders from the local database after app startup.
/// IDs are namespaced by activity type to avoid collisions between tables.
class ReminderSync {
  ReminderSync(this._db);
  final AppDatabase _db;

  Future<void> sync() async {
    final service = LocalNotificationService.instance;
    await service.cancelAll();
    final assignments = await _db.select(_db.assignments).get();
    for (final item in assignments) {
      final due = item.extendedDeadline ?? item.originalDeadline;
      if (!item.isCompleted) {
        await service.scheduleAt(
          id: 100000 + item.id,
          title: 'Assignment deadline: ${item.title}',
          body: 'Your assignment deadline is approaching.',
          reminderAt: due.subtract(const Duration(days: 1)),
        );
      } else {
        await service.cancel(100000 + item.id);
      }
    }

    final exams = await _db.select(_db.exams).get();
    for (final item in exams) {
      await service.scheduleAt(
        id: 200000 + item.id,
        title: 'Upcoming exam',
        body: item.examType,
        reminderAt: item.examDate.subtract(const Duration(days: 1)),
      );
    }

    final phases = await _db.select(_db.projectPhases).get();
    for (final item in phases) {
      if (!item.isCompleted) {
        await service.scheduleAt(
          id: 300000 + item.id,
          title: 'Project phase deadline: ${item.title}',
          body: 'A project phase deadline is approaching.',
          reminderAt: item.deadline.subtract(const Duration(days: 1)),
        );
      } else {
        await service.cancel(300000 + item.id);
      }
    }

    final events = await _db.select(_db.events).get();
    for (final event in events) {
      if (!event.hasReminder) {
        await service.cancel(400000 + event.id);
        continue;
      }
      final metadata = await _db.customSelect(
        'SELECT reminder_minutes FROM campuslife_event_metadata WHERE event_id = ?',
        variables: [Variable.withInt(event.id)],
      ).get();
      final minutes = metadata.isEmpty
          ? 60
          : metadata.first.read<int>('reminder_minutes');
      await service.scheduleAt(
        id: 400000 + event.id,
        title: 'Upcoming event: ${event.title}',
        body: event.location,
        reminderAt: event.eventDate.subtract(Duration(minutes: minutes)),
      );
    }
  }
}
