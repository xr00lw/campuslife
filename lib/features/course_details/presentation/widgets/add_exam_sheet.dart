import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/time_utils.dart';
import '../../../../data/repositories/exam_repository.dart';
import '../../../../domain/enums/exam_type.dart';
import '../../../../shared/widgets/app_date_picker.dart';
import '../../../../shared/widgets/form_sheet.dart';

/// Form to add a midterm, final or quiz.
class AddExamSheet extends ConsumerStatefulWidget {
  const AddExamSheet({super.key, required this.courseId});

  final int courseId;

  static Future<void> show(BuildContext context, int courseId) => showFormSheet(
        context,
        (_) => AddExamSheet(courseId: courseId),
      );

  @override
  ConsumerState<AddExamSheet> createState() => _AddExamSheetState();
}

class _AddExamSheetState extends ConsumerState<AddExamSheet> {
  final _room = TextEditingController();
  final _seat = TextEditingController();
  final _topics = TextEditingController();
  ExamType _type = ExamType.midterm;
  DateTime _date = _defaultDate();
  TimeOfDay _time = const TimeOfDay(hour: 10, minute: 0);
  String? _error;

  static DateTime _defaultDate() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 14);
  }

  @override
  void dispose() {
    _room.dispose();
    _seat.dispose();
    _topics.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
      lastDate: DateTime(today.year + 2, today.month, today.day),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    final strings = AppStrings.of(context);
    final room = _room.text.trim();
    if (room.isEmpty) {
      setState(() => _error = strings.examRoomRequired);
      return;
    }

    final seat = _seat.text.trim();
    final topics = _topics.text.trim();
    final navigator = Navigator.of(context);
    await ref.read(examRepositoryProvider).addExam(
          courseId: widget.courseId,
          type: _type,
          date: DateTime(
            _date.year,
            _date.month,
            _date.day,
            _time.hour,
            _time.minute,
          ),
          classroom: room,
          seatNumber: seat.isEmpty ? null : seat,
          topics: topics.isEmpty ? null : topics,
        );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return FormSheet(
      title: strings.addExam,
      submitLabel: strings.save,
      onSubmit: _submit,
      error: _error,
      children: [
        DropdownButtonFormField<ExamType>(
          value: _type,
          decoration: InputDecoration(labelText: strings.examTypeField),
          items: [
            for (final type in ExamType.values)
              DropdownMenuItem(
                value: type,
                child: Text(strings.examTypeLabel(type)),
              ),
          ],
          onChanged: (value) => setState(() => _type = value ?? _type),
        ),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: PickerField(
                label: strings.dateField,
                value: AppDateFormat.full(_date, strings.locale),
                icon: Icons.calendar_today_outlined,
                onTap: _pickDate,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: PickerField(
                label: strings.timeField,
                value: strings.time(formatHhmm(_time.hour, _time.minute)),
                icon: Icons.schedule,
                onTap: _pickTime,
              ),
            ),
          ],
        ),
        TextField(
          controller: _room,
          decoration: InputDecoration(labelText: strings.locationField),
        ),
        TextField(
          controller: _seat,
          decoration: InputDecoration(labelText: strings.seatOptionalField),
        ),
        TextField(
          controller: _topics,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(labelText: strings.topicsOptionalField),
        ),
      ],
    );
  }
}
