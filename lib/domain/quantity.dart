import 'package:intl/intl.dart';

import 'recipe_types.dart';

const _fractions = {
  '½': 1 / 2,
  '⅓': 1 / 3,
  '⅔': 2 / 3,
  '¼': 1 / 4,
  '¾': 3 / 4,
  '⅛': 1 / 8,
};

/// [quantity] for [wanted] portions of a recipe written for [base]. Without a
/// valid base the quantity stays as it is.
double? scaleQuantity(double? quantity, {double? base, double? wanted}) {
  if (quantity == null || base == null || wanted == null) return quantity;
  if (base <= 0 || wanted <= 0) return quantity;
  return quantity * wanted / base;
}

/// Writes an amount the way a cookbook does: "1½" spoons, "1,5" kg.
String formatQuantity(double value, String language, {Unit? unit}) {
  if (!(unit?.isMetric ?? false)) {
    final whole = value.floor();
    final rest = value - whole;
    for (final MapEntry(key: sign, value: part) in _fractions.entries) {
      if ((rest - part).abs() < 0.02) return whole == 0 ? sign : '$whole$sign';
    }
  }
  final digits = value >= 100
      ? 0
      : value >= 10
      ? 1
      : 2;
  return (NumberFormat.decimalPattern(language)
        ..minimumFractionDigits = 0
        ..maximumFractionDigits = digits)
      .format(value);
}

/// Reads "2", "1,5", "1.5", "1/2", "1 1/2", "½" and "1½". Returns null for
/// anything else, such as "a pinch".
double? parseQuantity(String text) {
  final match = RegExp(
    r'^(\d+(?:[.,]\d+)?)?\s*(?:(\d+)\s*/\s*(\d+)|([½⅓⅔¼¾⅛]))?$',
  ).firstMatch(text.trim());
  if (match == null) {
    return null;
  }
  // "11/2" would otherwise read as 1 and 1/2.
  final plain = RegExp(r'^(\d+)\s*/\s*(\d+)$').firstMatch(text.trim());
  if (plain != null) return _divide(plain[1]!, plain[2]!);
  final whole = match[1];
  var value = whole == null ? 0.0 : double.parse(whole.replaceAll(',', '.'));
  if (match[2] != null) {
    final part = _divide(match[2]!, match[3]!);
    if (part == null) return null;
    value += part;
  }
  value += _fractions[match[4]] ?? 0;
  return value > 0 && value.isFinite ? value : null;
}

double? _divide(String a, String b) {
  final (x, y) = (int.tryParse(a), int.tryParse(b));
  return x == null || y == null || x == 0 || y == 0 ? null : x / y;
}

/// Reads a timer of at least a second and at most a day.
Duration? parseTimerMinutes(String text) {
  final minutes = parseQuantity(text);
  if (minutes == null || minutes * 60 < 1 || minutes > 1440) return null;
  return Duration(seconds: (minutes * 60).round());
}
