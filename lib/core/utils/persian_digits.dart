const _latin = '0123456789';
const _persian = '۰۱۲۳۴۵۶۷۸۹';

/// Converts Latin digits in [input] to Persian digits.
String toPersianDigits(String input) {
  var result = input;
  for (var i = 0; i < _latin.length; i++) {
    result = result.replaceAll(_latin[i], _persian[i]);
  }
  return result;
}

/// Formats [value] with digits matching the active language.
String localizedDigits(Object value, {required bool persian}) {
  final text = value.toString();
  return persian ? toPersianDigits(text) : text;
}
