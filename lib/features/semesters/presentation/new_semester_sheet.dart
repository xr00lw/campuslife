import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/app_date_format.dart';
import '../../../data/repositories/semester_repository.dart';
import '../../../shared/widgets/app_date_picker.dart';

/// Bottom sheet to start a new semester.
class NewSemesterSheet extends ConsumerStatefulWidget {
  const NewSemesterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const NewSemesterSheet(),
    );
  }

  @override
  ConsumerState<NewSemesterSheet> createState() => _NewSemesterSheetState();
}

class _NewSemesterSheetState extends ConsumerState<NewSemesterSheet> {
  final _titleController = TextEditingController();
  DateTime _start = DateUtils.dateOnly(DateTime.now());
  late DateTime _end = DateTime(_start.year, _start.month + 4, _start.day);
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool isStart}) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showAppDatePicker(
      context: context,
      initialDate: isStart ? _start : _end,
      firstDate: DateTime(today.year - 1, today.month, today.day),
      lastDate: DateTime(today.year + 3, today.month, today.day),
    );
    if (picked == null) return;
    setState(() => isStart ? _start = picked : _end = picked);
  }

  Future<void> _submit() async {
    final strings = AppStrings.of(context);
    final title = _titleController.text.trim();

    if (title.isEmpty) {
      setState(() => _error = strings.semesterTitleRequired);
      return;
    }
    if (!_end.isAfter(_start)) {
      setState(() => _error = strings.semesterDatesError);
      return;
    }

    final navigator = Navigator.of(context);
    await ref
        .read(semesterRepositoryProvider)
        .createSemester(title: title, start: _start, end: _end);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    Widget dateField(String label, DateTime value, bool isStart) => Expanded(
          child: InkWell(
            onTap: () => _pick(isStart: isStart),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                suffixIcon: const Icon(Icons.calendar_today_outlined),
              ),
              child: Text(AppDateFormat.dayMonth(value, strings.locale)),
            ),
          ),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.createSemester, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(labelText: strings.semesterTitleField),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                dateField(strings.startDateField, _start, true),
                const SizedBox(width: AppSpacing.sm),
                dateField(strings.endDateField, _end, false),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            FilledButton(onPressed: _submit, child: Text(strings.save)),
          ],
        ),
      ),
    );
  }
}
