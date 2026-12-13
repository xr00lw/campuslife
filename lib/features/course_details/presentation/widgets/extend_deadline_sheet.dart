import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../data/models/assignment_item.dart';
import '../../../../data/repositories/assignment_repository.dart';
import '../../../../shared/widgets/app_date_picker.dart';

/// Bottom sheet to extend an assignment deadline (original date is kept).
class ExtendDeadlineSheet extends ConsumerStatefulWidget {
  const ExtendDeadlineSheet({super.key, required this.item});

  final AssignmentItem item;

  static Future<void> show(BuildContext context, AssignmentItem item) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ExtendDeadlineSheet(item: item),
    );
  }

  @override
  ConsumerState<ExtendDeadlineSheet> createState() =>
      _ExtendDeadlineSheetState();
}

class _ExtendDeadlineSheetState extends ConsumerState<ExtendDeadlineSheet> {
  final _reasonController = TextEditingController();
  late DateTime _newDate;

  @override
  void initState() {
    super.initState();
    final current = widget.item.effectiveDeadline;
    _newDate = DateTime(current.year, current.month, current.day + 1);
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  /// Extensions always end at 23:59 of the chosen day.
  DateTime get _newDeadline =>
      DateTime(_newDate.year, _newDate.month, _newDate.day, 23, 59);

  bool get _isValid => _newDeadline.isAfter(widget.item.effectiveDeadline);

  Future<void> _pickDate() async {
    final current = widget.item.effectiveDeadline;
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _newDate,
      firstDate: DateUtils.dateOnly(current),
      lastDate: DateTime(current.year + 1, current.month, current.day),
    );
    if (picked != null) setState(() => _newDate = picked);
  }

  Future<void> _submit() async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final reason = _reasonController.text.trim();

    await ref.read(assignmentRepositoryProvider).extendDeadline(
          assignmentId: widget.item.assignment.id,
          newDeadline: _newDeadline,
          reason: reason.isEmpty ? null : reason,
        );

    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          strings.extensionDone(
            AppDateFormat.dayMonth(_newDeadline, strings.locale),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final item = widget.item;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.extendSheetTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              item.assignment.title,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              strings.originalDeadline(
                AppDateFormat.dayMonth(
                  item.assignment.originalDeadline,
                  strings.locale,
                ),
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: strings.newDeadlineField,
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                  errorText: _isValid ? null : strings.extensionError,
                ),
                child: Text(AppDateFormat.full(_newDate, strings.locale)),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _reasonController,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: strings.reasonField,
                hintText: strings.reasonHint,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: _isValid ? _submit : null,
              child: Text(strings.submitExtension),
            ),
          ],
        ),
      ),
    );
  }
}
