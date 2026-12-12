import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

import 'persian_digits.dart';

/// Locale-aware date formatting: Jalali for Persian, Gregorian for English.
abstract final class AppDateFormat {
  /// e.g. "دوشنبه ۱۹ آبان ۱۴۰۵" or "Mon, Nov 9".
  static String full(DateTime date, Locale locale) {
    if (locale.languageCode == 'fa') {
      final j = Jalali.fromDateTime(date);
      final f = j.formatter;
      return toPersianDigits('${f.wN} ${j.day} ${f.mN} ${j.year}');
    }
    return DateFormat('EEE, MMM d').format(date);
  }

  /// e.g. "۲۵ آبان" or "Nov 25".
  static String dayMonth(DateTime date, Locale locale) {
    if (locale.languageCode == 'fa') {
      final j = Jalali.fromDateTime(date);
      return toPersianDigits('${j.day} ${j.formatter.mN}');
    }
    return DateFormat('MMM d').format(date);
  }
}
