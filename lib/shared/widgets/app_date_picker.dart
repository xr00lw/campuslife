import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/utils/persian_digits.dart';

/// Shows a date picker matching the app language: a Jalali picker for
/// Persian, the Material (Gregorian) picker for English.
Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  if (AppStrings.of(context).isPersian) {
    return showDialog<DateTime>(
      context: context,
      builder: (_) => _JalaliDatePickerDialog(
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
      ),
    );
  }
  return showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
  );
}

class _JalaliDatePickerDialog extends StatefulWidget {
  const _JalaliDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_JalaliDatePickerDialog> createState() =>
      _JalaliDatePickerDialogState();
}

class _JalaliDatePickerDialogState extends State<_JalaliDatePickerDialog> {
  late int _year;
  late int _month;
  late int _day;

  @override
  void initState() {
    super.initState();
    final initial = Jalali.fromDateTime(widget.initialDate);
    _year = initial.year;
    _month = initial.month;
    _day = initial.day;
  }

  int get _monthLength => Jalali(_year, _month, 1).monthLength;

  void _update({int? year, int? month, int? day}) {
    setState(() {
      _year = year ?? _year;
      _month = month ?? _month;
      _day = day ?? _day;
      if (_day > _monthLength) _day = _monthLength;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final firstYear = Jalali.fromDateTime(widget.firstDate).year;
    final lastYear = Jalali.fromDateTime(widget.lastDate).year;

    return AlertDialog(
      title: Text(strings.dayField),
      content: Row(
        children: [
          Expanded(
            child: _Dropdown(
              label: strings.year,
              value: _year,
              values: [for (var y = firstYear; y <= lastYear; y++) y],
              textOf: (y) => toPersianDigits('$y'),
              onChanged: (y) => _update(year: y),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Dropdown(
              label: strings.month,
              value: _month,
              values: [for (var m = 1; m <= 12; m++) m],
              textOf: (m) => Jalali(_year, m, 1).formatter.mN,
              onChanged: (m) => _update(month: m),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Dropdown(
              label: strings.day,
              value: _day,
              values: [for (var d = 1; d <= _monthLength; d++) d],
              textOf: (d) => toPersianDigits('$d'),
              onChanged: (d) => _update(day: d),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            Jalali(_year, _month, _day).toDateTime(),
          ),
          child: Text(strings.confirm),
        ),
      ],
    );
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({
    required this.label,
    required this.value,
    required this.values,
    required this.textOf,
    required this.onChanged,
  });

  final String label;
  final int value;
  final List<int> values;
  final String Function(int) textOf;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: [
        for (final item in values)
          DropdownMenuItem(value: item, child: Text(textOf(item))),
      ],
      onChanged: (selected) {
        if (selected != null) onChanged(selected);
      },
    );
  }
}
