import 'package:flutter_blueprint/core/logging/buffer/log_redactor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LogRedactor', () {
    test('masks sensitive headers case-insensitively', () {
      final redacted = LogRedactor.redactHeaders(<String, dynamic>{
        'Authorization': 'Bearer secretToken123',
        'X-Device-Session': 'sess-987654',
        'X-App-ID': 'dev.blueprint.app.flutter_blueprint',
      });

      expect(redacted['Authorization'], 'Bea***123');
      expect(redacted['X-Device-Session'], 'ses***654');
      expect(redacted['X-App-ID'], 'dev.blueprint.app.flutter_blueprint');
    });

    test('recursively masks sensitive keys in maps, lists, and JSON strings', () {
      final input = <String, dynamic>{
        'username': 'alice',
        'password': 'mySecretPassword',
        'nested': <String, dynamic>{'pin': '1234', 'otp': '998877'},
        'items': <dynamic>[
          <String, dynamic>{'token': 'abcdefg'},
        ],
      };

      final redacted = LogRedactor.redactValue(input) as Map<String, dynamic>;
      expect(redacted['username'], 'alice');
      expect(redacted['password'], 'myS***ord');
      expect((redacted['nested'] as Map<String, dynamic>)['pin'], '***');
      expect((redacted['nested'] as Map<String, dynamic>)['otp'], '***');
      expect(
        ((redacted['items'] as List<dynamic>).first
            as Map<String, dynamic>)['token'],
        'abc***efg',
      );

      final redactedJson = LogRedactor.redactJsonString(
        '{"username":"bob","password":"secretValue"}',
      );
      expect(redactedJson, '{"username":"bob","password":"sec***lue"}');
    });
  });
}
