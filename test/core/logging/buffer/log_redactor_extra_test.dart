import 'package:flutter_blueprint/core/logging/buffer/log_redactor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LogRedactor masks newly synced password and pin fields', () {
    final redacted = LogRedactor.redactValue(<String, Object?>{
      'password_old': 'secret123',
      'password_confirm': 'secret456',
      'pin_old': '123456',
      'pin_confirm': '654321',
      'user_pin': '112233',
      'label': 'visible',
    }) as Map<String, dynamic>;

    expect(redacted['password_old'], isNot('secret123'));
    expect(redacted['password_confirm'], isNot('secret456'));
    expect(redacted['pin_old'], '***');
    expect(redacted['pin_confirm'], '***');
    expect(redacted['user_pin'], '***');
    expect(redacted['label'], 'visible');
  });
}
