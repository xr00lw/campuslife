import 'package:campuslife/core/utils/calendar_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JalaliCalendarSystem', () {
    const system = JalaliCalendarSystem();
    // 22 Azar 1405 = 13 Dec 2026.
    final anyDayInAzar = DateTime(2026, 12, 13);

    test('finds the first day and length of the month', () {
      expect(system.firstOfMonth(anyDayInAzar), DateTime(2026, 11, 22));
      expect(system.daysInMonth(anyDayInAzar), 30);
      expect(system.dayOfMonth(anyDayInAzar), 22);
    });

    test('adds months across the year boundary', () {
      expect(system.addMonths(anyDayInAzar, 1), DateTime(2026, 12, 22));
      expect(system.addMonths(anyDayInAzar, -1), DateTime(2026, 10, 23));
    });

    test('month grid starts on Saturday with leading blanks', () {
      final cells = system.monthCells(anyDayInAzar);
      // 22 Azar 1405 (first of month) is a Sunday -> one blank after Saturday.
      expect(cells.first, isNull);
      expect(cells[1], DateTime(2026, 11, 22));
      expect(cells.whereType<DateTime>().length, 30);
    });
  });

  group('GregorianCalendarSystem', () {
    const system = GregorianCalendarSystem();

    test('handles month length and navigation', () {
      expect(system.daysInMonth(DateTime(2028, 2, 10)), 29);
      expect(system.addMonths(DateTime(2026, 12, 13), 1), DateTime(2027, 1));
    });

    test('month grid starts on Monday', () {
      // 1 Dec 2026 is a Tuesday -> one blank before it.
      final cells = system.monthCells(DateTime(2026, 12, 13));
      expect(cells.first, isNull);
      expect(cells[1], DateTime(2026, 12, 1));
    });
  });
}
