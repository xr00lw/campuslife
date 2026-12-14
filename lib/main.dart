import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/providers/settings_providers.dart';
import 'data/database/app_database.dart';
import 'data/database/database_provider.dart';
import 'data/seed/mock_data_seeder.dart';
import 'data/notifications/local_notification_service.dart';
import 'data/notifications/reminder_sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalNotificationService.instance.initialize();

  // Open the local database and fill it with sample data on first launch.
  final database = AppDatabase();
  await MockDataSeeder(database).seedIfEmpty();
  await ReminderSync(database).sync();
  final preferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const CampusLifeApp(),
    ),
  );
}
