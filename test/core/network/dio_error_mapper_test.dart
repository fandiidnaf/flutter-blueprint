import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/network/dio_error_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final requestOptions = RequestOptions(path: '/v1/test');

  group('extractApiErrorMessage', () {
    test('extracts first non-empty trimmed message from candidate keys', () {
      expect(
        extractApiErrorMessage(<String, Object?>{
          'error_message': '   ',
          'message': ' Invalid credentials ',
        }),
        'Invalid credentials',
      );
      expect(
        extractApiErrorMessage(<String, Object?>{'msg': 'Token expired'}),
        'Token expired',
      );
      expect(
        extractApiErrorMessage(<String, Object?>{'error': 'Unexpected failure'}),
        'Unexpected failure',
      );
    });

    test('returns null for non-map or empty payloads', () {
      expect(extractApiErrorMessage('plain string'), isNull);
      expect(extractApiErrorMessage(<String, Object?>{}), isNull);
    });
  });

  group('mapDioException', () {
    test('maps timeout phases, badCertificate, cancel, and connectionError', () {
      expect(
        mapDioException(
          DioException(
            requestOptions: requestOptions,
            type: DioExceptionType.connectionTimeout,
          ),
        ).type,
        NetworkExceptionType.connectionTimeout,
      );
      expect(
        mapDioException(
          DioException(
            requestOptions: requestOptions,
            type: DioExceptionType.sendTimeout,
          ),
        ).type,
        NetworkExceptionType.sendTimeout,
      );
      expect(
        mapDioException(
          DioException(
            requestOptions: requestOptions,
            type: DioExceptionType.receiveTimeout,
          ),
        ).type,
        NetworkExceptionType.receiveTimeout,
      );
      expect(
        mapDioException(
          DioException(
            requestOptions: requestOptions,
            type: DioExceptionType.badCertificate,
          ),
        ).type,
        NetworkExceptionType.badCertificate,
      );
      expect(
        mapDioException(
          DioException(
            requestOptions: requestOptions,
            type: DioExceptionType.cancel,
          ),
        ).type,
        NetworkExceptionType.cancelled,
      );
      expect(
        mapDioException(
          DioException(
            requestOptions: requestOptions,
            type: DioExceptionType.connectionError,
          ),
        ).type,
        NetworkExceptionType.noConnection,
      );
    });

    test('maps badResponse status codes, message, and errorCode', () {
      final validation = mapDioException(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.badResponse,
          response: Response<Map<String, Object?>>(
            requestOptions: requestOptions,
            statusCode: 422,
            data: <String, Object?>{
              'error_message': 'Validation failed',
              'error_code': 'VALIDATION_ERR',
            },
          ),
        ),
      );
      expect(validation.type, NetworkExceptionType.validation);
      expect(validation.statusCode, 422);
      expect(validation.errorCode, 'VALIDATION_ERR');
      expect(validation.message, 'Validation failed');

      final server = mapDioException(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.badResponse,
          response: Response<void>(
            requestOptions: requestOptions,
            statusCode: 503,
          ),
        ),
      );
      expect(server.type, NetworkExceptionType.server);
      expect(server.statusCode, 503);
    });

    test('maps SocketException under unknown to noConnection', () {
      final mapped = mapDioException(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.unknown,
          error: const SocketException('Network unreachable'),
        ),
      );
      expect(mapped.type, NetworkExceptionType.noConnection);
    });
  });
}
