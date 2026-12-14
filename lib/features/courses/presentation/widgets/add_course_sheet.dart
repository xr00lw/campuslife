import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../data/repositories/course_repository.dart';
import '../../../../data/repositories/semester_repository.dart';
import '../../../../shared/widgets/form_sheet.dart';

/// Form to add a course to the active semester.
class AddCourseSheet extends ConsumerStatefulWidget {
  const AddCourseSheet({super.key});

  static Future<void> show(BuildContext context) =>
      showFormSheet(context, (_) => const AddCourseSheet());

  @override
  ConsumerState<AddCourseSheet> createState() => _AddCourseSheetState();
}

class _AddCourseSheetState extends ConsumerState<AddCourseSheet> {
  static const _palette = [
    '#2563EB',
    '#0D9488',
    '#7C3AED',
    '#D97706',
    '#DB2777',
    '#0EA5E9',
    '#16A34A',
    '#DC2626',
  ];

  final _title = TextEditingController();
  final _code = TextEditingController();
  final _instructor = TextEditingController();
  final _room = TextEditingController();
  int _credits = 3;
  String _colorHex = _palette.first;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _code.dispose();
    _instructor.dispose();
    _room.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final strings = AppStrings.of(context);
    final semester = ref.read(activeSemesterProvider).valueOrNull;
    final title = _title.text.trim();
    final code = _code.text.trim();
    final instructor = _instructor.text.trim();

    if (semester == null) {
      setState(() => _error = strings.noActiveSemester);
      return;
    }
    if (title.isEmpty || code.isEmpty || instructor.isEmpty) {
      setState(() => _error = strings.missingCourseFields);
      return;
    }

    final room = _room.text.trim();
    final navigator = Navigator.of(context);
    await ref.read(courseRepositoryProvider).addCourse(
          semesterId: semester.id,
          title: title,
          code: code,
          instructor: instructor,
          credits: _credits,
          colorHex: _colorHex,
          defaultRoom: room.isEmpty ? null : room,
        );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;

    return FormSheet(
      title: strings.addCourse,
      submitLabel: strings.save,
      onSubmit: _submit,
      error: _error,
      children: [
        TextField(
          controller: _title,
          decoration: InputDecoration(labelText: strings.courseNameField),
        ),
        TextField(
          controller: _code,
          decoration: InputDecoration(labelText: strings.courseCodeField),
        ),
        TextField(
          controller: _instructor,
          decoration: InputDecoration(labelText: strings.instructorField),
        ),
        DropdownButtonFormField<int>(
          value: _credits,
          decoration: InputDecoration(labelText: strings.creditsLabel),
          items: [
            for (var credits = 1; credits <= 6; credits++)
              DropdownMenuItem(
                value: credits,
                child: Text(strings.creditCount(credits)),
              ),
          ],
          onChanged: (value) => setState(() => _credits = value ?? _credits),
        ),
        TextField(
          controller: _room,
          decoration: InputDecoration(labelText: strings.roomOptionalField),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final hex in _palette)
              GestureDetector(
                onTap: () => setState(() => _colorHex = hex),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colorFromHex(hex),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: hex == _colorHex ? scheme.onSurface : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
