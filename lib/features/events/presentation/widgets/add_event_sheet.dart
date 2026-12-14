import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/time_utils.dart';
import '../../../../data/repositories/event_repository.dart';
import '../../../../domain/enums/event_category.dart';
import '../../../../shared/widgets/app_date_picker.dart';

/// Bottom sheet form to create an event.
class AddEventSheet extends ConsumerStatefulWidget {
  const AddEventSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const AddEventSheet(),
    );
  }

  @override
  ConsumerState<AddEventSheet> createState() => _AddEventSheetState();
}

class _AddEventSheetState extends ConsumerState<AddEventSheet> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _organizerController = TextEditingController();

  EventCategory _category = EventCategory.academic;
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  TimeOfDay _time = const TimeOfDay(hour: 16, minute: 0);
  bool _hasReminder = false;
  int _reminderMinutes = 60;
  String? _posterPath;
  bool _showError = false;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _organizerController.dispose();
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

  Future<void> _pickPoster() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
      maxWidth: 1800,
    );
    if (picked == null) return;
    final directory = await getApplicationDocumentsDirectory();
    final posterDirectory = Directory('${directory.path}/event_posters');
    await posterDirectory.create(recursive: true);
    final extension = picked.name.contains('.')
        ? picked.name.substring(picked.name.lastIndexOf('.'))
        : '.jpg';
    final destination = File(
      '${posterDirectory.path}/poster_${DateTime.now().microsecondsSinceEpoch}$extension',
    );
    await File(picked.path).copy(destination.path);
    if (mounted) setState(() => _posterPath = destination.path);
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final location = _locationController.text.trim();
    if (title.isEmpty || location.isEmpty) {
      setState(() => _showError = true);
      return;
    }

    final organizer = _organizerController.text.trim();
    final navigator = Navigator.of(context);
    await ref.read(eventRepositoryProvider).addEvent(
          title: title,
          category: _category,
          date: DateTime(
            _date.year,
            _date.month,
            _date.day,
            _time.hour,
            _time.minute,
          ),
          location: location,
          organizer: organizer.isEmpty ? null : organizer,
          hasReminder: _hasReminder,
          reminderMinutes: _reminderMinutes,
          posterPath: _posterPath,
        );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.addEventTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(labelText: strings.eventTitleField),
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<EventCategory>(
              value: _category,
              decoration: InputDecoration(labelText: strings.categoryField),
              items: [
                for (final category in EventCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Text(strings.eventCategoryLabel(category)),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _category = value ?? _category),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: InkWell(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: strings.dateField,
                        suffixIcon: const Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(AppDateFormat.full(_date, strings.locale)),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: InkWell(
                    onTap: _pickTime,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: strings.timeField,
                        suffixIcon: const Icon(Icons.schedule),
                      ),
                      child: Text(
                        strings.time(formatHhmm(_time.hour, _time.minute)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _locationController,
              decoration: InputDecoration(labelText: strings.locationField),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _organizerController,
              decoration: InputDecoration(labelText: strings.organizerField),
            ),
            OutlinedButton.icon(
              onPressed: _pickPoster,
              icon: const Icon(Icons.image_outlined),
              label: Text(_posterPath == null ? 'Choose event poster' : 'Change event poster'),
            ),
            if (_posterPath != null) ...[
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(_posterPath!), height: 130,
                    width: double.infinity, fit: BoxFit.cover),
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(strings.reminderField),
              value: _hasReminder,
              onChanged: (value) => setState(() => _hasReminder = value),
            ),
            if (_hasReminder) ...[
              const SizedBox(height: AppSpacing.xs),
              DropdownButtonFormField<int>(
                value: _reminderMinutes,
                decoration: const InputDecoration(labelText: 'Remind me before'),
                items: const [
                  DropdownMenuItem(value: 10, child: Text('10 minutes')),
                  DropdownMenuItem(value: 30, child: Text('30 minutes')),
                  DropdownMenuItem(value: 60, child: Text('1 hour')),
                  DropdownMenuItem(value: 1440, child: Text('1 day')),
                  DropdownMenuItem(value: 10080, child: Text('1 week')),
                ],
                onChanged: (value) => setState(() => _reminderMinutes = value ?? 60),
              ),
            ],
            if (_showError)
              Text(
                strings.missingEventFields,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(onPressed: _submit, child: Text(strings.save)),
          ],
        ),
      ),
    );
  }
}
