import 'package:campuslife/core/utils/time_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('minutesOfDay parses HH:mm', () {
    expect(minutesOfDay('00:00'), 0);
    expect(minutesOfDay('08:30'), 510);
    expect(minutesOfDay('23:59'), 1439);
  });

  test('formatHhmm zero-pads', () {
    expect(formatHhmm(8, 5), '08:05');
    expect(formatHhmm(13, 30), '13:30');
  });
}
