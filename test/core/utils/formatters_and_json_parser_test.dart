import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/utils/currency_formatter.dart';
import 'package:flutter_blueprint/core/utils/date_formatter.dart';
import 'package:flutter_blueprint/core/utils/json_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CurrencyFormatter, DateFormatter & JsonParser', () {
    test('formats rupiah and expressions accurately', () {
      expect(CurrencyFormatter.formatRupiah(7000), 'Rp 7.000');
      expect(CurrencyFormatter.formatRupiah(-500), '-Rp 500');
      expect(
        CurrencyFormatter.formatExpression('(5000+2500)×3'),
        '(5.000 + 2.500) × 3',
      );
    });

    test('formats dates in en and id locales', () {
      final dt = DateTime(2026, 3, 31, 14, 5);
      expect(
        DateFormatter.formatDateTime(dt, localeCode: 'en'),
        '31 March 2026 • 14:05',
      );
      expect(
        DateFormatter.formatDateTime(dt, localeCode: 'id'),
        '31 Maret 2026 • 14:05',
      );
    });

    test('JsonParser enforces types and required fields', () {
      expect(
        () => JsonParser.optionalInt(<String, dynamic>{'price': 'bad'}, 'price'),
        throwsA(
          isA<NetworkException>()
              .having((e) => e.type, 'type', NetworkExceptionType.parse)
              .having((e) => e.errorCode, 'errorCode', AppFailure.dataFormatCode),
        ),
      );

      expect(
        () => JsonParser.requireField<String>('  ', field: 'name'),
        throwsA(isA<NetworkException>()),
      );

      expect(JsonParser.requireField<String>('Valid', field: 'name'), 'Valid');
    });
  });
}
