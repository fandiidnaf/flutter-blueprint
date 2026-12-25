import 'package:flutter_blueprint/core/utils/date_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateFormatter', () {
    test('formatIsoDate pads year, month, and day to YYYY-MM-DD', () {
      expect(DateFormatter.formatIsoDate(DateTime(2026, 3, 7)), '2026-03-07');
      expect(DateFormatter.formatIsoDate(DateTime(2026, 12, 25)), '2026-12-25');
    });

    test('formatDateTime formats localized month names for en and id', () {
      final sample = DateTime(2026, 3, 31, 14, 5);
      expect(
        DateFormatter.formatDateTime(sample, localeCode: 'en'),
        '31 March 2026 • 14:05',
      );
      expect(
        DateFormatter.formatDateTime(sample, localeCode: 'id'),
        '31 Maret 2026 • 14:05',
      );
    });
  });
}
