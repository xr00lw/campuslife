import 'package:flutter/material.dart';

import '../../core/theme/status_colors.dart';
import '../../domain/enums/assignment_status.dart';

/// Small pill showing a status label in that status's colors.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, required this.label});

  final AssignmentStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final style = context.statusColors.of(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: style.bg,
        border: Border.all(color: style.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: style.fg,
            ),
      ),
    );
  }
}
