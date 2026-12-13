import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/enums/event_category.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';

class EventRepository {
  EventRepository(this._db);

  final AppDatabase _db;

  /// Every event, earliest first.
  Stream<List<Event>> watchAll() {
    final query = _db.select(_db.events)
      ..orderBy([(e) => OrderingTerm.asc(e.eventDate)]);
    return query.watch();
  }

  Future<void> addEvent({
    required String title,
    required EventCategory category,
    required DateTime date,
    required String location,
    String? organizer,
    bool hasReminder = false,
  }) async {
    await _db.into(_db.events).insert(
          EventsCompanion.insert(
            title: title,
            category: category.name,
            eventDate: date,
            location: location,
            organizer: Value(organizer),
            hasReminder: Value(hasReminder),
          ),
        );
  }

  Future<void> deleteEvent(int id) async {
    await (_db.delete(_db.events)..where((e) => e.id.equals(id))).go();
  }
}

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => EventRepository(ref.watch(databaseProvider)),
);
