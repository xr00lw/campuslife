import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../data/repositories/project_repository.dart';
import '../../../../shared/widgets/app_date_picker.dart';
import '../../../../shared/widgets/form_sheet.dart';

/// Form to add a multi-phase project.
class AddProjectSheet extends ConsumerStatefulWidget {
  const AddProjectSheet({super.key, required this.courseId});

  final int courseId;

  static Future<void> show(BuildContext context, int courseId) => showFormSheet(
        context,
        (_) => AddProjectSheet(courseId: courseId),
      );

  @override
  ConsumerState<AddProjectSheet> createState() => _AddProjectSheetState();
}

/// Editable state of one phase in the form.
class _PhaseForm {
  _PhaseForm(this.deadline);

  final title = TextEditingController();
  final tasks = TextEditingController();
  final description = TextEditingController();
  DateTime deadline;

  void dispose() {
    title.dispose();
    tasks.dispose();
    description.dispose();
  }
}

class _AddProjectSheetState extends ConsumerState<AddProjectSheet> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _phases = <_PhaseForm>[_PhaseForm(_deadlineIn(14))];
  String? _error;

  static DateTime _deadlineIn(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + days);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    for (final phase in _phases) {
      phase.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDeadline(_PhaseForm phase) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showAppDatePicker(
      context: context,
      initialDate: phase.deadline.isBefore(today) ? today : phase.deadline,
      firstDate: today,
      lastDate: DateTime(today.year + 2, today.month, today.day),
    );
    if (picked != null) setState(() => phase.deadline = picked);
  }

  Future<void> _submit() async {
    final strings = AppStrings.of(context);
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = strings.titleRequired);
      return;
    }

    final description = _description.text.trim();
    final drafts = [
      for (var i = 0; i < _phases.length; i++)
        PhaseDraft(
          title: _phases[i].title.text.trim().isEmpty
              ? strings.phaseHint(i + 1)
              : _phases[i].title.text.trim(),
          deadline: DateTime(
            _phases[i].deadline.year,
            _phases[i].deadline.month,
            _phases[i].deadline.day,
            23,
            59,
          ),
          description: _phases[i].description.text.trim().isEmpty
              ? null
              : _phases[i].description.text.trim(),
          tasks: [
            for (final line in _phases[i].tasks.text.split('\n'))
              if (line.trim().isNotEmpty) line.trim(),
          ],
        ),
    ];

    final navigator = Navigator.of(context);
    await ref.read(projectRepositoryProvider).addProject(
          courseId: widget.courseId,
          title: title,
          description: description.isEmpty ? null : description,
          phases: drafts,
        );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);

    return FormSheet(
      title: strings.addProject,
      submitLabel: strings.save,
      onSubmit: _submit,
      error: _error,
      children: [
        TextField(
          controller: _title,
          decoration: InputDecoration(labelText: strings.projectTitleField),
        ),
        TextField(
          controller: _description,
          minLines: 2,
          maxLines: 4,
          decoration:
              InputDecoration(labelText: strings.descriptionOptionalField),
        ),
        Text(strings.phasesField, style: theme.textTheme.titleMedium),
        for (var i = 0; i < _phases.length; i++)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _phases[i].title,
                          decoration: InputDecoration(
                            labelText: strings.phaseHint(i + 1),
                          ),
                        ),
                      ),
                      if (_phases.length > 1)
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() {
                            _phases.removeAt(i).dispose();
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  PickerField(
                    label: strings.phaseDeadlineField,
                    value: AppDateFormat.full(
                      _phases[i].deadline,
                      strings.locale,
                    ),
                    icon: Icons.calendar_today_outlined,
                    onTap: () => _pickDeadline(_phases[i]),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _phases[i].description,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Phase description (optional)'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _phases[i].tasks,
                    minLines: 2,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: strings.phaseTasksField,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => setState(
              () => _phases.add(_PhaseForm(_deadlineIn(14 * (_phases.length + 1)))),
            ),
            icon: const Icon(Icons.add),
            label: Text(strings.addPhase),
          ),
        ),
      ],
    );
  }
}
