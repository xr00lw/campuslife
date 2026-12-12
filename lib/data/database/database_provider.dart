import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Single [AppDatabase] instance shared by all repositories.
final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
