import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Schedules device-local notifications. No account or backend is required.
class LocalNotificationService {
  LocalNotificationService._();
  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'campuslife_reminders',
        'CampusLife reminders',
        description: 'Reminders for events and academic activities',
        importance: Importance.high,
      ),
    );
  }

  Future<void> scheduleAt({
    required int id,
    required String title,
    required String body,
    required DateTime reminderAt,
  }) async {
    if (!reminderAt.isAfter(DateTime.now())) {
      await cancel(id);
      return;
    }
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(reminderAt, tz.UTC),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'campuslife_reminders',
          'CampusLife reminders',
          channelDescription: 'Reminders for academic activities and events',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> scheduleEvent({
    required int id,
    required String title,
    required DateTime eventDate,
    required int minutesBefore,
    required String location,
  }) async {
    final reminderAt = eventDate.subtract(Duration(minutes: minutesBefore));
    if (!reminderAt.isAfter(DateTime.now())) {
      await cancel(id);
      return;
    }
    await scheduleAt(
      id: id,
      title: 'Upcoming event: $title',
      body: '$location • ${minutesBefore >= 60 ? '${minutesBefore ~/ 60} hour(s)' : '$minutesBefore minutes'} from now',
      reminderAt: reminderAt,
    );
  }

  Future<void> cancel(int id) => _plugin.cancel(id);

  Future<void> cancelAll() => _plugin.cancelAll();
}
