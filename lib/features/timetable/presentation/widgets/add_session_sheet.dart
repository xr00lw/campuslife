import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/time_utils.dart';
import '../../../../data/repositories/timetable_repository.dart';
import '../../../courses/application/courses_providers.dart';
import '../../application/timetable_providers.dart';

/// Bottom sheet to add a weekly class session to a course.
class AddSessionSheet extends ConsumerStatefulWidget {
  const AddSessionSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const AddSessionSheet(),
    );
  }

  @override
  ConsumerState<AddSessionSheet> createState() => _AddSessionSheetState();
}

class _AddSessionSheetState extends ConsumerState<AddSessionSheet> {
  final _roomController = TextEditingController();
  int? _courseId;
  late int _day = ref.read(selectedDayProvider);
  TimeOfDay _start = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 10, minute: 0);
  String? _error;
  bool _repeatWeekly = true;

  @override
  void dispose() {
    _roomController.dispose();
    super.dispose();
  }

  String _hhmm(TimeOfDay time) => formatHhmm(time.hour, time.minute);

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
    );
    if (picked == null) return;
    setState(() => isStart ? _start = picked : _end = picked);
  }

  Future<void> _submit() async {
    final strings = AppStrings.of(context);
    final room = _roomController.text.trim();

    if (_courseId == null || room.isEmpty) {
      setState(() => _error = strings.missingFields);
      return;
    }
    if (minutesOfDay(_hhmm(_end)) <= minutesOfDay(_hhmm(_start))) {
      setState(() => _error = strings.invalidTimeRange);
      return;
    }

    final navigator = Navigator.of(context);
    await ref.read(timetableRepositoryProvider).addSession(
          courseId: _courseId!,
          dayOfWeek: _day,
          startTime: _hhmm(_start),
          endTime: _hhmm(_end),
          classroom: room,
          repeatWeekly: _repeatWeekly,
        );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final courses = ref.watch(courseSummariesProvider).valueOrNull ?? const [];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.addClassTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int>(
              value: _courseId,
              isExpanded: true,
              decoration: InputDecoration(labelText: strings.courseField),
              items: [
                for (final summary in courses)
                  DropdownMenuItem(
                    value: summary.course.id,
                    child: Text(summary.course.title),
                  ),
              ],
              onChanged: (id) {
                setState(() {
                  _courseId = id;
                  final summary = courses.where((s) => s.course.id == id);
                  final room = summary.firstOrNull?.course.defaultRoom;
                  if (_roomController.text.isEmpty && room != null) {
                    _roomController.text = room;
                  }
                });
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<int>(
              value: _day,
              decoration: InputDecoration(labelText: strings.dayField),
              items: [
                for (var day = 1; day <= 7; day++)
                  DropdownMenuItem(value: day, child: Text(strings.dayName(day))),
              ],
              onChanged: (day) => setState(() => _day = day ?? _day),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _TimeField(
                    label: strings.startTimeField,
                    value: strings.time(_hhmm(_start)),
                    onTap: () => _pickTime(isStart: true),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _TimeField(
                    label: strings.endTimeField,
                    value: strings.time(_hhmm(_end)),
                    onTap: () => _pickTime(isStart: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _roomController,
              decoration: InputDecoration(labelText: strings.classroomField),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Repeat every week'),
              value: _repeatWeekly,
              onChanged: (value) => setState(() => _repeatWeekly = value),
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

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.schedule),
        ),
        child: Text(value),
      ),
    );
  }
}
