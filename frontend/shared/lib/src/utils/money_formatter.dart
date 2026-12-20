/// Formats integer paise amounts into Indian Rupees with Indian digit grouping.
abstract final class MoneyFormatter {
  /// Formats [paise] (integer) as `₹` with Indian grouping (e.g. `48230000` -> `₹4,82,300`).
  ///
  /// When [includeZeroPaise] is `false` (default), exact rupee amounts omit `.00`.
  /// Non-zero paise are always shown with two decimals (e.g. `28550` -> `₹285.50`).
  static String formatPaise(int paise, {bool includeZeroPaise = false}) {
    final isNegative = paise < 0;
    final absPaise = paise.abs();
    final rupees = absPaise ~/ 100;
    final remainder = absPaise % 100;

    final groupedRupees = _formatIndianInt(rupees);
    final sign = isNegative ? '-' : '';

    if (remainder == 0 && !includeZeroPaise) {
      return '$sign₹$groupedRupees';
    }

    final paisePart = remainder.toString().padLeft(2, '0');
    return '$sign₹$groupedRupees.$paisePart';
  }

  static String _formatIndianInt(int value) {
    final digits = value.toString();
    if (digits.length <= 3) {
      return digits;
    }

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
