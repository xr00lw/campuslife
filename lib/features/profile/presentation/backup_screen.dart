import 'package:cross_file/cross_file.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers/settings_providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/backup/backup_exporter.dart';
import '../../../data/backup/backup_importer.dart';
import '../../../shared/widgets/confirm_dialog.dart';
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
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
          subject: 'CampusLife backup',
        ),
      );
      ref.read(lastBackupProvider.notifier).markNow();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(strings.exportFailed)));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _restore() async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'JSON',
          extensions: ['json'],
          mimeTypes: ['application/json', 'text/plain'],
        ),
      ],
    );
    if (file == null || !mounted) return;

    final confirmed = await showConfirmDialog(
      context,
      title: strings.restoreConfirmTitle,
      body: strings.restoreConfirmBody,
      confirmLabel: strings.restoreConfirm,
      destructive: true,
    );
    if (!confirmed) return;

    try {
      final text = await file.readAsString();
      await ref.read(backupImporterProvider).restore(text);
      ref.invalidate(backupSummaryProvider);
      messenger.showSnackBar(SnackBar(content: Text(strings.restoreDone)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(strings.restoreFailed)));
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
          const SizedBox(height: AppSpacing.sm),
          SettingsCard(
            title: strings.restoreTitle,
            child: OutlinedButton.icon(
              onPressed: _restore,
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(strings.restoreButton),
            ),
          ),
        ],
      ),
    );
  }
}
