import 'package:flutter/material.dart';

import '../../domain/enums/assignment_status.dart';

/// Foreground / background / border triple for one academic status.
@immutable
class StatusStyle {
  const StatusStyle({required this.fg, required this.bg, required this.border});

  final Color fg;
  final Color bg;
  final Color border;

  static StatusStyle lerp(StatusStyle a, StatusStyle b, double t) {
    return StatusStyle(
      fg: Color.lerp(a.fg, b.fg, t)!,
      bg: Color.lerp(a.bg, b.bg, t)!,
      border: Color.lerp(a.border, b.border, t)!,
    );
  }
}

/// Status colors for both themes, read via `Theme.of(context).extension`.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.notStarted,
    required this.inProgress,
    required this.completed,
    required this.overdue,
    required this.extended,
  });

  final StatusStyle notStarted;
  final StatusStyle inProgress;
  final StatusStyle completed;
  final StatusStyle overdue;
  final StatusStyle extended;

  static const light = StatusColors(
    notStarted: StatusStyle(
      fg: Color(0xFF475569),
      bg: Color(0xFFF1F5F9),
      border: Color(0xFFCBD5E1),
    ),
    inProgress: StatusStyle(
      fg: Color(0xFF1D4ED8),
      bg: Color(0xFFEFF6FF),
      border: Color(0xFFBFDBFE),
    ),
    completed: StatusStyle(
      fg: Color(0xFF15803D),
      bg: Color(0xFFF0FDF4),
      border: Color(0xFFBBF7D0),
    ),
    overdue: StatusStyle(
      fg: Color(0xFFB91C1C),
      bg: Color(0xFFFEF2F2),
      border: Color(0xFFFECACA),
    ),
    extended: StatusStyle(
      fg: Color(0xFFB45309),
      bg: Color(0xFFFFFBEB),
      border: Color(0xFFFDE68A),
    ),
  );

  static const dark = StatusColors(
    notStarted: StatusStyle(
      fg: Color(0xFFAAB6C5),
      bg: Color(0xFF1B2330),
      border: Color(0xFF303B4C),
    ),
    inProgress: StatusStyle(
      fg: Color(0xFF8AB4F8),
      bg: Color(0xFF233B63),
      border: Color(0xFF465366),
    ),
    completed: StatusStyle(
      fg: Color(0xFF4ADE80),
      bg: Color(0xFF14422A),
      border: Color(0xFF166534),
    ),
    overdue: StatusStyle(
      fg: Color(0xFFF87171),
      bg: Color(0xFF451A1A),
      border: Color(0xFF7F1D1D),
    ),
    extended: StatusStyle(
      fg: Color(0xFFFBBF24),
      bg: Color(0xFF45260A),
      border: Color(0xFF78350F),
    ),
  );

  StatusStyle of(AssignmentStatus status) {
    return switch (status) {
      AssignmentStatus.notStarted => notStarted,
      AssignmentStatus.inProgress => inProgress,
      AssignmentStatus.completed => completed,
      AssignmentStatus.overdue => overdue,
      AssignmentStatus.extended => extended,
    };
  }

  @override
  StatusColors copyWith({
    StatusStyle? notStarted,
    StatusStyle? inProgress,
    StatusStyle? completed,
    StatusStyle? overdue,
    StatusStyle? extended,
  }) {
    return StatusColors(
      notStarted: notStarted ?? this.notStarted,
      inProgress: inProgress ?? this.inProgress,
      completed: completed ?? this.completed,
      overdue: overdue ?? this.overdue,
      extended: extended ?? this.extended,
    );
  }

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) return this;
    return StatusColors(
      notStarted: StatusStyle.lerp(notStarted, other.notStarted, t),
      inProgress: StatusStyle.lerp(inProgress, other.inProgress, t),
      completed: StatusStyle.lerp(completed, other.completed, t),
      overdue: StatusStyle.lerp(overdue, other.overdue, t),
      extended: StatusStyle.lerp(extended, other.extended, t),
    );
  }
}

/// Shortcut for reading [StatusColors] from the current theme.
extension StatusColorsContext on BuildContext {
  StatusColors get statusColors => Theme.of(this).extension<StatusColors>()!;
}
