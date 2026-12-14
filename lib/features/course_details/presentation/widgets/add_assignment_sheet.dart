import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../data/repositories/assignment_repository.dart';
import '../../../../shared/widgets/app_date_picker.dart';
import '../../../../shared/widgets/form_sheet.dart';

/// Form to add an assignment with its checklist questions.
class AddAssignmentSheet extends ConsumerStatefulWidget {
  const AddAssignmentSheet({super.key, required this.courseId});

  final int courseId;

  static Future<void> show(BuildContext context, int courseId) => showFormSheet(
        context,
        (_) => AddAssignmentSheet(courseId: courseId),
      );

  @override
  ConsumerState<AddAssignmentSheet> createState() => _AddAssignmentSheetState();
}

class _AddAssignmentSheetState extends ConsumerState<AddAssignmentSheet> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _questions = <TextEditingController>[TextEditingController()];
  DateTime _date = _defaultDate();
  String? _error;

  static DateTime _defaultDate() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 7);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    for (final controller in _questions) {
      controller.dispose();
    }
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

  Future<void> _submit() async {
    final strings = AppStrings.of(context);
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = strings.titleRequired);
      return;
    }

    final description = _description.text.trim();
    final questions = [
      for (final controller in _questions)
        if (controller.text.trim().isNotEmpty) controller.text.trim(),
    ];
    final navigator = Navigator.of(context);
    await ref.read(assignmentRepositoryProvider).addAssignment(
          courseId: widget.courseId,
          title: title,
          description: description.isEmpty ? null : description,
          deadline: DateTime(_date.year, _date.month, _date.day, 23, 59),
          checklist: questions,
        );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);

    return FormSheet(
      title: strings.addAssignment,
      submitLabel: strings.save,
      onSubmit: _submit,
      error: _error,
      children: [
        TextField(
          controller: _title,
          decoration: InputDecoration(labelText: strings.assignmentTitleField),
        ),
        TextField(
          controller: _description,
          minLines: 2,
          maxLines: 4,
          decoration:
              InputDecoration(labelText: strings.descriptionOptionalField),
        ),
        PickerField(
          label: strings.deadlineField,
          value: AppDateFormat.full(_date, strings.locale),
          icon: Icons.calendar_today_outlined,
          onTap: _pickDate,
        ),
        Text(strings.questionsField, style: theme.textTheme.titleMedium),
        for (var i = 0; i < _questions.length; i++)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _questions[i],
                  decoration: InputDecoration(
                    labelText: strings.questionHint(i + 1),
                  ),
                ),
              ),
              if (_questions.length > 1)
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() {
                    _questions.removeAt(i).dispose();
                  }),
                ),
            ],
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () =>
                setState(() => _questions.add(TextEditingController())),
            icon: const Icon(Icons.add),
            label: Text(strings.addQuestion),
          ),
        ),
      ],
    );
  }
}
