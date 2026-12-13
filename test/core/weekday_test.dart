import 'package:campuslife/core/utils/weekday.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps Dart weekdays to the Persian week (Sat=1 ... Fri=7)', () {
    expect(persianWeekday(DateTime(2026, 12, 12)), 1); // Saturday
    expect(persianWeekday(DateTime(2026, 12, 13)), 2); // Sunday
    expect(persianWeekday(DateTime(2026, 12, 14)), 3); // Monday
    expect(persianWeekday(DateTime(2026, 12, 17)), 6); // Thursday
    expect(persianWeekday(DateTime(2026, 12, 18)), 7); // Friday
  });
}
