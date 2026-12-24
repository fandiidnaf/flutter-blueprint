import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/config/api_host.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/network/api_client.dart';
import 'package:flutter_blueprint/core/storage/session/session_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class _FakeRequestOptions extends Fake implements RequestOptions {}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeRequestOptions());
  });

  group('ApiClient', () {
    late EnvConfig envConfig;
    late InMemorySessionStore sessionStore;
    late _MockHttpClientAdapter adapter;
    late int unauthorizedCalls;
    late ApiClient apiClient;

    setUp(() {
      envConfig = EnvConfig.fromEnvironment(fallbackFlavor: AppFlavor.dev);
      sessionStore = InMemorySessionStore();
      adapter = _MockHttpClientAdapter();
      unauthorizedCalls = 0;
      apiClient = ApiClient(
        envConfig: envConfig,
        sessionStore: sessionStore,
        logger: const AppLogger(enabled: false),
        onUnauthorized: () => unauthorizedCalls++,
      );
      apiClient.rawDio.httpClientAdapter = adapter;
    });

    test(
      'routes request to selected ApiHost and attaches Bearer and tenant headers',
      () async {
        await sessionStore.saveSession(
          accessToken: 'tok-123',
          userId: 'u-1',
          tenantId: 't-9',
          deviceSession: 'ds-7',
        );

        RequestOptions? captured;
        when(() => adapter.fetch(any(), any(), any())).thenAnswer((inv) async {
          captured = inv.positionalArguments.first as RequestOptions;
          return ResponseBody.fromString(
            jsonEncode(<String, Object>{'ok': true}),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        });

        final response = await apiClient.get<Map<String, dynamic>>(
          '/v1/session',
          host: ApiHost.auth,
        );

        expect(response.data?['ok'], isTrue);
        expect(captured?.baseUrl, 'https://dev-auth.example.com');
        expect(captured?.headers['X-App-ID'], envConfig.appId);
        expect(captured?.headers['Authorization'], 'Bearer tok-123');
        expect(captured?.headers['X-User-ID'], 'u-1');
        expect(captured?.headers['X-Tenant-ID'], 't-9');
        expect(captured?.headers['X-Device-Session'], 'ds-7');
      },
    );

    test('extracts error_message on 401 and triggers onUnauthorized', () async {
      when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
        return ResponseBody(
          Stream<Uint8List>.value(
            Uint8List.fromList(
              utf8.encode(
                jsonEncode(<String, String>{
                  'error_message': 'Session expired',
                }),
              ),
            ),
          ),
          401,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });

      await expectLater(
        () => apiClient.get<dynamic>('/profile'),
        throwsA(
          isA<NetworkException>()
              .having((e) => e.type, 'type', NetworkExceptionType.unauthorized)
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.message, 'message', 'Session expired'),
        ),
      );
      expect(unauthorizedCalls, 1);
    });

    test('hides technical DioException message on connection errors', () async {
      when(() => adapter.fetch(any(), any(), any())).thenThrow(
        DioException.connectionError(
          requestOptions: RequestOptions(path: '/test'),
          reason: 'SocketException: Failed host lookup',
        ),
      );

      await expectLater(
        () => apiClient.get<dynamic>('/test'),
        throwsA(
          isA<NetworkException>()
              .having((e) => e.type, 'type', NetworkExceptionType.noConnection)
              .having((e) => e.message, 'message', isNull),
        ),
      );
    });
  });
}
