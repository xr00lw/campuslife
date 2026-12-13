import 'dart:ui';

/// Parses a `#RRGGBB` string (as stored in `courses.color_hex`).
Color colorFromHex(String hex) {
  final value = int.parse(hex.replaceFirst('#', ''), radix: 16);
  return Color(0xFF000000 | value);
}
