import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/backup/backup_exporter.dart';
import '../application/backup_providers.dart';
import 'widgets/settings_card.dart';

/// Local data overview and JSON backup export.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _exporting = false;

  Future<void> _export() async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);

    try {
      final file = await ref.read(backupExporterProvider).exportToFile();
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/json')],
        subject: 'CampusLife backup',
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(strings.exportFailed)));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final success = theme.extension<FeedbackColors>()!.success;
    final summary = ref.watch(backupSummaryProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.backupTitle, style: theme.textTheme.titleLarge),
            Text(
              strings.backupSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: success.withValues(alpha: 0.1),
              border: Border.all(color: success),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, color: success),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.privacyTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: success,
                        ),
                      ),
                      Text(strings.privacyBody),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SettingsCard(
            title: strings.storageStatus,
            child: Text(
              summary == null
                  ? '…'
                  : strings.storageSummary(summary.courses, summary.assignments),
              style: theme.textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SettingsCard(
            title: strings.exportTitle,
            child: FilledButton.icon(
              onPressed: _exporting ? null : _export,
              icon: _exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_outlined),
              label: Text(strings.exportButton),
            ),
          ),
        ],
      ),
    );
  }
}
