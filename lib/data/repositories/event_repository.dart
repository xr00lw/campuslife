import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/enums/event_category.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../notifications/local_notification_service.dart';

class EventRepository {
  EventRepository(this._db);
  final AppDatabase _db;

  Stream<List<Event>> watchAll() {
    final query = _db.select(_db.events)
      ..orderBy([(e) => OrderingTerm.asc(e.eventDate)]);
    return query.watch();
  }

  Future<Map<String, Object?>?> metadata(int eventId) async {
    final rows = await _db.customSelect(
      'SELECT reminder_minutes, poster_path FROM campuslife_event_metadata WHERE event_id = ?',
      variables: [Variable.withInt(eventId)],
    ).get();
    if (rows.isEmpty) return null;
    return {
      'reminderMinutes': rows.first.read<int>('reminder_minutes'),
      'posterPath': rows.first.readNullable<String>('poster_path'),
    };
  }

  Future<int> addEvent({
    required String title,
    required EventCategory category,
    required DateTime date,
    required String location,
    String? organizer,
    bool hasReminder = false,
    int reminderMinutes = 60,
    String? posterPath,
  }) async {
    final id = await _db.into(_db.events).insert(
      EventsCompanion.insert(
        title: title,
        category: category.name,
        eventDate: date,
        location: location,
        organizer: Value(organizer),
        hasReminder: Value(hasReminder),
      ),
    );
    await _db.customStatement(
      'INSERT OR REPLACE INTO campuslife_event_metadata(event_id, reminder_minutes, poster_path) VALUES (?, ?, ?)',
      [id, reminderMinutes, posterPath],
    );
    if (hasReminder) {
      await LocalNotificationService.instance.scheduleEvent(
        id: 400000 + id,
        title: title,
        eventDate: date,
        minutesBefore: reminderMinutes,
        location: location,
      );
    }
    return id;
  }

  Future<void> deleteEvent(int id) async {
    await LocalNotificationService.instance.cancel(400000 + id);
    await _db.customStatement(
      'DELETE FROM campuslife_event_metadata WHERE event_id = ?', [id]);
    await (_db.delete(_db.events)..where((e) => e.id.equals(id))).go();
  }
}

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => EventRepository(ref.watch(databaseProvider)),
);
