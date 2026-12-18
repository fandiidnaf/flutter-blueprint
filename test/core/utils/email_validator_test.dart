import 'package:flutter_blueprint/core/utils/email_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EmailValidator', () {
    test('accepts valid standard, tagged, subdomain, and multi-label emails', () {
      expect(EmailValidator.isValid('user@example.com'), isTrue);
      expect(EmailValidator.isValid('  admin_1@blueprint.io  '), isTrue);
      expect(
        EmailValidator.isValid('first.last+promo@store.example.co.id'),
        isTrue,
      );
      expect(EmailValidator.isValid('a@b.io'), isTrue);
    });

    test('rejects malformed local parts, domains, TLDs, and whitespace', () {
      expect(EmailValidator.isValid(''), isFalse);
      expect(EmailValidator.isValid('   '), isFalse);
      expect(EmailValidator.isValid('plainaddress'), isFalse);
      expect(EmailValidator.isValid('@example.com'), isFalse);
      expect(EmailValidator.isValid('user@'), isFalse);
      expect(EmailValidator.isValid('user@localhost'), isFalse);
      expect(EmailValidator.isValid('user..name@example.com'), isFalse);
      expect(EmailValidator.isValid('.user@example.com'), isFalse);
      expect(EmailValidator.isValid('user.@example.com'), isFalse);
      expect(EmailValidator.isValid('user@.example.com'), isFalse);
      expect(EmailValidator.isValid('user@example..com'), isFalse);
      expect(EmailValidator.isValid('user@-example.com'), isFalse);
      expect(EmailValidator.isValid('user@example-.com'), isFalse);
      expect(EmailValidator.isValid('user@example.c'), isFalse);
      expect(EmailValidator.isValid('user@example.123'), isFalse);
      expect(EmailValidator.isValid('user name@example.com'), isFalse);
      expect(EmailValidator.isValid('a@b@example.com'), isFalse);
    });

    test('rejects oversized local part (> 64) or total (> 254)', () {
      final longLocal = '${'a' * 65}@example.com';
      final longTotal = '${'a' * 64}@${'b' * 190}.com';
      expect(EmailValidator.isValid(longLocal), isFalse);
      expect(EmailValidator.isValid(longTotal), isFalse);
    });
  });
}
