import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/storage/session/session_store.dart';

/// Injects standard client and session headers onto outgoing requests.
class AuthHeaderInterceptor extends Interceptor {
  AuthHeaderInterceptor({required this.envConfig, required this.sessionStore});

  final EnvConfig envConfig;
  final ISessionStore sessionStore;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-App-ID'] = envConfig.appId;
    options.headers['Accept'] = 'application/json';

    final token = sessionStore.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    final userId = sessionStore.userId;
    if (userId != null && userId.isNotEmpty) {
      options.headers['X-User-ID'] = userId;
    }

    final tenantId = sessionStore.tenantId;
    if (tenantId != null && tenantId.isNotEmpty) {
      options.headers['X-Tenant-ID'] = tenantId;
    }

    final deviceSession = sessionStore.deviceSession;
    if (deviceSession != null && deviceSession.isNotEmpty) {
      options.headers['X-Device-Session'] = deviceSession;
    }

    handler.next(options);
  }
}
