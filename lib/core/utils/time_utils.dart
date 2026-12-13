/// Minutes since midnight for an "HH:mm" string.
int minutesOfDay(String hhmm) {
  final parts = hhmm.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

/// Formats a time as zero-padded "HH:mm" (the format stored in the database).
String formatHhmm(int hour, int minute) {
  return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
