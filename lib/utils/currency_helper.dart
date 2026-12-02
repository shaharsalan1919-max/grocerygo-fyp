/// Formats numbers into clean Pakistani Rupees with comma grouping
/// (e.g. 540 -> "Rs. 540", 1450 -> "Rs. 1,450", 15000 -> "Rs. 15,000").
String formatPkr(num amount, {bool showSign = false}) {
  final rounded = amount.round();
  final isNegative = rounded < 0;
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write(',');
    }
  }

  final sign = isNegative ? '-' : (showSign && rounded > 0 ? '+' : '');
  return '${sign}Rs. $buffer';
}

/// Formats product order volumes cleanly (e.g. 1420 -> "1.4k+ orders").
String formatOrderCount(int count) {
  if (count >= 1000) {
    final k = (count / 100).floor() / 10;
    final text = k == k.truncateToDouble()
        ? k.toStringAsFixed(0)
        : k.toStringAsFixed(1);
    return '${text}k+ orders';
  }
  return '$count+ orders';
}
