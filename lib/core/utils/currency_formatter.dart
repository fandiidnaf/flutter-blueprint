import 'package:intl/intl.dart';

/// Shared currency and numeric expression formatting helpers.
abstract final class CurrencyFormatter {
  static final NumberFormat _idDecimal = NumberFormat.decimalPattern('id_ID');
  static final RegExp _digitsGroupRegex = RegExp(r'(\d)(?=(\d{3})+(?!\d))');
  static final RegExp _digitRunRegex = RegExp(r'\d+');

  /// Formats [amount] as Indonesian Rupiah (e.g. `Rp 7.000`, `Rp 0`, `-Rp 500`).
  static String formatRupiah(num amount, {bool includePrefix = true}) {
    final rounded = amount.round();
    final isNegative = rounded < 0;
    final formattedDigits = _idDecimal.format(rounded.abs());
    if (!includePrefix) {
      return isNegative ? '-$formattedDigits' : formattedDigits;
    }
    return isNegative ? '-Rp $formattedDigits' : 'Rp $formattedDigits';
  }

  /// Formats an arbitrary-precision [BigInt] [amount] as Indonesian Rupiah
  /// (or plain thousand-grouped digits when [includePrefix] is `false`).
  static String formatRupiahBigInt(BigInt amount, {bool includePrefix = true}) {
    final isNegative = amount.isNegative;
    final formattedDigits = formatDigits(amount.abs().toString());
    if (!includePrefix) {
      return isNegative ? '-$formattedDigits' : formattedDigits;
    }
    return isNegative ? '-Rp $formattedDigits' : 'Rp $formattedDigits';
  }

  /// Formats a raw integer string using `.` thousand separators
  /// without prefix (e.g. `1234567` -> `1.234.567`).
  static String formatDigits(String rawDigits) {
    if (rawDigits.isEmpty) return '0';
    return rawDigits.replaceAllMapped(
      _digitsGroupRegex,
      (match) => '${match.group(1)}.',
    );
  }

  /// Formats operands inside an arithmetic expression with `.` thousand
  /// separators and readable operator spacing, omitting any currency prefix
  /// (e.g. `(5000+2500)×3` -> `(5.000 + 2.500) × 3`).
  static String formatExpression(String rawExpression) {
    final trimmed = rawExpression.trim();
    if (trimmed.isEmpty) return '';

    final withFormattedNumbers = trimmed.replaceAllMapped(
      _digitRunRegex,
      (match) => formatDigits(match.group(0)!),
    );

    final buffer = StringBuffer();
    for (var i = 0; i < withFormattedNumbers.length; i++) {
      final ch = withFormattedNumbers[i];
      final prev = i > 0 ? withFormattedNumbers[i - 1] : null;
      final isBinaryMinus =
          ch == '-' &&
          prev != null &&
          prev != '(' &&
          prev != '+' &&
          prev != '-' &&
          prev != '×' &&
          prev != '/';
      final isBinaryOp =
          ch == '+' || ch == '×' || ch == '/' || isBinaryMinus;
      if (isBinaryOp) {
        buffer.write(' $ch ');
      } else {
        buffer.write(ch);
      }
    }
    return buffer.toString().trimRight();
  }
}
