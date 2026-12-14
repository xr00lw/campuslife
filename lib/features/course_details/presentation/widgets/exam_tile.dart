import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/time_utils.dart';
import '../../../../data/models/exam_item.dart';
import '../../../../data/repositories/exam_repository.dart';
import '../../../../domain/enums/assignment_status.dart';
import '../../../../shared/widgets/confirm_dialog.dart';

/// Exam card with countdown box, details and a study-progress slider.
class ExamTile extends ConsumerStatefulWidget {
  const ExamTile({super.key, required this.item});

  final ExamItem item;

  @override
  ConsumerState<ExamTile> createState() => _ExamTileState();
}

class _ExamTileState extends ConsumerState<ExamTile> {
  /// Slider value while dragging; null when showing the saved value.
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final exam = widget.item.exam;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final daysLeft = DateUtils.dateOnly(exam.examDate)
        .difference(DateUtils.dateOnly(DateTime.now()))
        .inDays;
    final isPast = exam.examDate.isBefore(DateTime.now());
    final prep = _dragValue ?? exam.prepPercent.toDouble();

    final dateLine = '${AppDateFormat.full(exam.examDate, strings.locale)} • '
        '${strings.time(formatHhmm(exam.examDate.hour, exam.examDate.minute))}';
    final placeLine = [
      strings.classroom(exam.classroom),
      if (exam.seatNumber != null) strings.examSeat(exam.seatNumber!),
    ].join(' • ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CountdownBox(
                  label: isPast
                      ? strings.examHeld
                      : strings.daysLeftLabel(daysLeft),
                  status: isPast
                      ? AssignmentStatus.completed
                      : AssignmentStatus.overdue,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              strings.examTypeLabel(widget.item.type),
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          IconButton(
                            tooltip: strings.delete,
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _delete(strings),
                          ),
                        ],
                      ),
                      Text(dateLine, style: muted),
                      Text(placeLine, style: muted),
                    ],
                  ),
                ),
              ],
            ),
            if (exam.topics != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(strings.examTopics, style: theme.textTheme.labelMedium),
              Text(exam.topics!, style: muted),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              strings.prepPercent(prep.round()),
              style: theme.textTheme.labelMedium,
            ),
            Slider(
              value: prep,
              max: 100,
              divisions: 20,
              onChanged: (value) => setState(() => _dragValue = value),
              onChangeEnd: (value) async {
                await ref
                    .read(examRepositoryProvider)
                    .setPrepPercent(exam.id, value.round());
                if (mounted) setState(() => _dragValue = null);
              },
            ),
          ],
        ),
      ),
    );
  }
}


extension on _ExamTileState {
  Future<void> _delete(AppStrings strings) async {
    final confirmed = await showConfirmDialog(
      context,
      title: strings.delete,
      body: strings.deleteConfirmBody(widget.item.course.title),
      confirmLabel: strings.delete,
      destructive: true,
    );
    if (confirmed) {
      await ref.read(examRepositoryProvider).deleteExam(widget.item.exam.id);
    }
  }
}

class _CountdownBox extends StatelessWidget {
  const _CountdownBox({required this.label, required this.status});

  final String label;
  final AssignmentStatus status;

  @override
  Widget build(BuildContext context) {
    final style = context.statusColors.of(status);
    return Container(
      width: 72,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: style.bg,
        border: Border.all(color: style.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: style.fg,
            ),
      ),
    );
  }
}
