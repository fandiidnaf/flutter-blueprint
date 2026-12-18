import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/config/logging_config.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/logging/buffer/app_log_buffer.dart';
import 'package:flutter_blueprint/core/logging/log_printer.dart';
import 'package:flutter_blueprint/core/network/logging/network_logging_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class _FakeRequestOptions extends Fake implements RequestOptions {}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeRequestOptions());
  });

  group('NetworkLoggingInterceptor', () {
    late _MockHttpClientAdapter adapter;

    setUp(() {
      adapter = _MockHttpClientAdapter();
    });

    test(
      'prints borderless copy-friendly sections and cURL with zero left borders',
      () async {
        final buffer = InMemoryLogBuffer();
        final lines = <String>[];
        const config = LoggingConfig(
          output: LogOutputSink.console,
          useColor: false,
          netMode: NetLogMode.full,
          redactConsole: true,
          printCurl: true,
        );
        final logger = AppLogger(
          enabled: true,
          config: config,
          buffer: buffer,
          printer: LogPrinter(config: config, consoleWriter: lines.add),
        );
        final dio = Dio(BaseOptions(baseUrl: 'https://dev-api.example.com'))
          ..httpClientAdapter = adapter
          ..interceptors.add(
            NetworkLoggingInterceptor(
              logger: logger,
              config: config,
              consoleLoggingEnabled: true,
            ),
          );

        when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
          return ResponseBody(
            Stream<Uint8List>.value(
              Uint8List.fromList(
                utf8.encode(
                  jsonEncode(<String, Object?>{
                    'status': 'success',
                    'data': <String, Object?>{'id': 1, 'token': 'tok-123456'},
                  }),
                ),
              ),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        });

        await dio.post<Map<String, dynamic>>(
          '/v1/login',
          options: Options(
            headers: <String, String>{
              'Authorization': 'Bearer secretTokenHeader1234',
            },
          ),
          data: <String, Object?>{
            'username': 'alice',
            'password': 'secretPassword',
          },
        );

        final output = lines.join('\n');
        expect(
          output,
          contains('---- ENDPOINT ----\nhttps://dev-api.example.com/v1/login'),
        );
        expect(output, contains('---- REQ HEADERS ----\n{\n'));
        expect(output, contains('"Authorization": "Bea***234"'));
        expect(
          output,
          contains(
            '---- REQ BODY ----\n{\n  "username": "alice",\n  "password": "sec***ord"\n}',
          ),
        );
        expect(output, contains('---- CURL ----\ncurl -X POST'));
        expect(output, contains('---- RES BODY ----\n{\n  "status": "success"'));

        for (final line in lines) {
          expect(line.startsWith('│'), isFalse);
          expect(line.startsWith('┌'), isFalse);
          expect(line.startsWith('└'), isFalse);
        }
      },
    );

    test(
      'records redacted HTTP req/resp into buffer even when console logging is disabled',
      () async {
        final buffer = InMemoryLogBuffer();
        final lines = <String>[];
        const config = LoggingConfig.prodDefaults();
        final logger = AppLogger(
          enabled: false,
          config: config,
          buffer: buffer,
          printer: LogPrinter(config: config, consoleWriter: lines.add),
        );
        final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
          ..httpClientAdapter = adapter
          ..interceptors.add(
            NetworkLoggingInterceptor(
              logger: logger,
              config: config,
              consoleLoggingEnabled: false,
            ),
          );

        when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
          return ResponseBody.fromString(
            jsonEncode(<String, Object?>{
              'status': 'error',
              'error_message': 'Failed',
            }),
            400,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        });

        await expectLater(
          () => dio.post<dynamic>(
            '/v1/login',
            data: <String, Object?>{'password': 'secretPassword'},
          ),
          throwsA(isA<DioException>()),
        );

        expect(lines, isEmpty);
        expect(buffer.logs, hasLength(2));
        expect(buffer.logs.first.details, '{"password":"sec***ord"}');
        expect(buffer.pinnedLogs, hasLength(1));
        expect(buffer.pinnedLogs.first.message, contains('-> 400'));
      },
    );
  });
}
