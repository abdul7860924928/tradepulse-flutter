/// Exact integer-paise monetary arithmetic and Indian Rupee (₹) formatting.
///
/// All prices, wallet balances, order values, invested costs, and P&L values
/// are represented as integer paise (`100 paise == ₹1.00`) so floating-point
/// rounding drift (e.g. `0.1 + 0.2 == 0.30000000000000004`) can never occur.
class Money {
  Money._();

  static const int paisePerRupee = 100;

  /// Converts a rupee literal (used only for seed configuration) to exact paise.
  static int fromRupees(num rupees) => (rupees * paisePerRupee).round();

  /// Parses a user-entered rupee string (e.g. "1250", "1250.5", "1250.75")
  /// directly into exact integer paise without floating-point arithmetic.
  /// Returns `null` if invalid or containing more than 2 decimal places.
  static int? parseToPaise(String raw) {
    final cleaned = raw.trim().replaceAll(',', '').replaceAll('₹', '').trim();
    if (cleaned.isEmpty) return null;
    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(cleaned);
    if (match == null) return null;
    final whole = int.tryParse(match.group(1)!);
    if (whole == null) return null;
    final fracStr = (match.group(2) ?? '').padRight(2, '0');
    final frac = int.tryParse(fracStr) ?? 0;
    return whole * paisePerRupee + frac;
  }

  /// Exact multiplication of integer quantity and unit price in paise.
  static int multiply(int quantity, int unitPricePaise) =>
      quantity * unitPricePaise;

  /// Exact integer division rounded half-away-from-zero using BigInt to avoid
  /// intermediate overflow for large holdings.
  static int roundDiv(int numerator, int denominator) {
    assert(denominator != 0, 'Denominator must not be zero');
    if (numerator == 0) return 0;

    final numBig = BigInt.from(numerator);
    final denBig = BigInt.from(denominator);
    final isNegative = numBig.isNegative != denBig.isNegative;
    final absNum = numBig.abs();
    final absDen = denBig.abs();

    final rounded = (absNum + (absDen ~/ BigInt.two)) ~/ absDen;
    return (isNegative ? -rounded : rounded).toInt();
  }

  /// Calculates percentage change in basis points * 100 (i.e. hundredths of a %).
  /// Example: +2.45% returns 245.
  static int percentHundredths(int deltaPaise, int basePaise) {
    if (basePaise == 0) return 0;
    return roundDiv(deltaPaise * 10000, basePaise);
  }

  /// Formats integer paise using Indian digit grouping (`₹12,34,567.89`).
  static String format(
    int paise, {
    bool showSymbol = true,
    bool showSign = false,
  }) {
    final isNegative = paise < 0;
    final absPaise = paise.abs();
    final rupees = absPaise ~/ paisePerRupee;
    final remPaise = absPaise % paisePerRupee;

    final signPrefix = isNegative
        ? '-'
        : (showSign && paise > 0)
        ? '+'
        : '';
    final symbolPrefix = showSymbol ? '₹' : '';
    final formattedRupees = _formatIndianInt(rupees);
    final formattedPaise = remPaise.toString().padLeft(2, '0');

    return '$signPrefix$symbolPrefix$formattedRupees.$formattedPaise';
  }

  /// Formats a signed change percentage (`+1.24%` / `-0.85%` / `0.00%`).
  static String formatPercent(
    int deltaPaise,
    int basePaise, {
    bool showSign = true,
  }) {
    final bp = percentHundredths(deltaPaise, basePaise);
    final isNegative = bp < 0;
    final absBp = bp.abs();
    final whole = absBp ~/ 100;
    final frac = (absBp % 100).toString().padLeft(2, '0');

    final signPrefix = isNegative
        ? '-'
        : (showSign && bp > 0)
        ? '+'
        : '';
    return '$signPrefix$whole.$frac%';
  }

  /// Formats compact INR values for dense chips (`₹5.00L`, `₹12.5K`).
  static String formatCompact(int paise) {
    final absPaise = paise.abs();
    final sign = paise < 0 ? '-' : '';
    final rupees = absPaise / paisePerRupee;

    if (rupees >= 10000000) {
      return '$sign₹${(rupees / 10000000).toStringAsFixed(2)}Cr';
    }
    if (rupees >= 100000) {
      return '$sign₹${(rupees / 100000).toStringAsFixed(2)}L';
    }
    if (rupees >= 1000) {
      return '$sign₹${(rupees / 1000).toStringAsFixed(1)}K';
    }
    return format(paise);
  }

  /// Formats integer with Indian grouping: last 3 digits, then groups of 2.
  static String _formatIndianInt(int value) {
    final digits = value.toString();
    if (digits.length <= 3) return digits;

    final lastThree = digits.substring(digits.length - 3);
    var remaining = digits.substring(0, digits.length - 3);
    final parts = <String>[];

    while (remaining.length > 2) {
      parts.add(remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      parts.add(remaining);
    }

    return '${parts.reversed.join(',')},$lastThree';
  }
}
