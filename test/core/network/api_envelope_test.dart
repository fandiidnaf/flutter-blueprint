import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/network/api_envelope.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiEnvelope', () {
    test('unwraps data for success envelope', () {
      final data = ApiEnvelope.unwrap(<String, Object?>{
        'status': 'success',
        'data': <String, Object?>{'id': 1},
      });
      expect(data, <String, Object?>{'id': 1});
    });

    test('throws validation NetworkException for error status', () {
      expect(
        () => ApiEnvelope.unwrap(<String, Object?>{
          'status': 'error',
          'error_message': 'Invalid input',
        }),
        throwsA(
          isA<NetworkException>()
              .having((e) => e.type, 'type', NetworkExceptionType.validation)
              .having((e) => e.message, 'message', 'Invalid input'),
        ),
      );
    });

    test('throws DATA_FORMAT parse NetworkException on non-map body', () {
      expect(
        () => ApiEnvelope.asMap('invalid'),
        throwsA(
          isA<NetworkException>()
              .having((e) => e.type, 'type', NetworkExceptionType.parse)
              .having((e) => e.errorCode, 'errorCode', 'DATA_FORMAT'),
        ),
      );
    });
  });
}
