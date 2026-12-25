/// Pure-Dart date & time formatting utilities.
abstract final class DateFormatter {
  static const List<String> _indonesianMonths = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _englishMonths = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// Formats [dateTime] as `31 Maret 2026 • 14:41` (`id`) or
  /// `31 March 2026 • 14:41` (`en`).
  static String formatDateTime(
    DateTime dateTime, {
    String localeCode = 'en',
  }) {
    final months =
        localeCode == 'id' ? _indonesianMonths : _englishMonths;
    final monthName = months[dateTime.month - 1];
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '${dateTime.day} $monthName ${dateTime.year} • $hour:$minute';
  }

  /// Formats [dateTime] as `YYYY-MM-DD` for backend query/body filters.
  static String formatIsoDate(DateTime dateTime) {
    final year = dateTime.year.toString().padLeft(4, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
