import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

import 'persian_digits.dart';

/// Month arithmetic and labels for one calendar (Jalali or Gregorian).
///
/// All dates are plain [DateTime]s; the system only decides where months
/// start and end and how they are named.
abstract class CalendarSystem {
  const CalendarSystem();

  /// [DateTime.weekday] value of the first column of the month grid.
  int get weekStartWeekday;

  /// Header labels, starting from [weekStartWeekday].
  List<String> get weekdayLabels;

  DateTime firstOfMonth(DateTime anyDay);
  int daysInMonth(DateTime anyDay);

  /// First day of the month [delta] months after the month of [anyDay].
  DateTime addMonths(DateTime anyDay, int delta);

  /// Day number shown in the calendar cell.
  int dayOfMonth(DateTime date);
  String monthTitle(DateTime anyDay);

  /// Grid cells for the month of [anyDay]: leading `null`s then every day.
  List<DateTime?> monthCells(DateTime anyDay) {
    final first = firstOfMonth(anyDay);
    final offset = (first.weekday - weekStartWeekday + 7) % 7;
    return [
      for (var i = 0; i < offset; i++) null,
      for (var i = 0; i < daysInMonth(first); i++)
        DateTime(first.year, first.month, first.day + i),
    ];
  }

  static CalendarSystem forLocale(Locale locale) {
    return locale.languageCode == 'fa'
        ? const JalaliCalendarSystem()
        : const GregorianCalendarSystem();
  }
}

class JalaliCalendarSystem extends CalendarSystem {
  const JalaliCalendarSystem();

  @override
  int get weekStartWeekday => DateTime.saturday;

  @override
  List<String> get weekdayLabels => const ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];

  @override
  DateTime firstOfMonth(DateTime anyDay) {
    final j = Jalali.fromDateTime(anyDay);
    return Jalali(j.year, j.month, 1).toDateTime();
  }

  @override
  int daysInMonth(DateTime anyDay) => Jalali.fromDateTime(anyDay).monthLength;

  @override
  DateTime addMonths(DateTime anyDay, int delta) {
    final j = Jalali.fromDateTime(anyDay);
    final monthIndex = j.year * 12 + (j.month - 1) + delta;
    return Jalali(monthIndex ~/ 12, monthIndex % 12 + 1, 1).toDateTime();
  }

  @override
  int dayOfMonth(DateTime date) => Jalali.fromDateTime(date).day;

  @override
  String monthTitle(DateTime anyDay) {
    final j = Jalali.fromDateTime(anyDay);
    return toPersianDigits('${j.formatter.mN} ${j.year}');
  }
}

class GregorianCalendarSystem extends CalendarSystem {
  const GregorianCalendarSystem();

  @override
  int get weekStartWeekday => DateTime.monday;

  @override
  List<String> get weekdayLabels =>
      const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  @override
  DateTime firstOfMonth(DateTime anyDay) => DateTime(anyDay.year, anyDay.month);

  @override
  int daysInMonth(DateTime anyDay) =>
      DateTime(anyDay.year, anyDay.month + 1, 0).day;

  @override
  DateTime addMonths(DateTime anyDay, int delta) =>
      DateTime(anyDay.year, anyDay.month + delta);

  @override
  int dayOfMonth(DateTime date) => date.day;

  @override
  String monthTitle(DateTime anyDay) => DateFormat('MMMM yyyy').format(anyDay);
}
