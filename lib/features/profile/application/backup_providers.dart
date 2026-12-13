import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/backup/backup_exporter.dart';

/// Counts shown on the backup screen; refreshed each time it opens.
final backupSummaryProvider = FutureProvider.autoDispose<BackupSummary>(
  (ref) => ref.watch(backupExporterProvider).loadSummary(),
);
