import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/config/api_host.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/storage/session_store.dart';
import 'package:flutter_blueprint/core/utils/app_logger.dart';

/// Request `options.extra` key used to route a request to a specific [ApiHost].
const String apiHostExtraKey = 'api_host';

/// Resolves `options.baseUrl` dynamically from [ApiHost] and [EnvConfig].
class BaseUrlInterceptor extends Interceptor {
  BaseUrlInterceptor({required this.envConfig});

  final EnvConfig envConfig;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final hostExtra = options.extra[apiHostExtraKey];
    final host = hostExtra is ApiHost ? hostExtra : ApiHost.main;
    options.baseUrl = envConfig.baseUrlFor(host);
    handler.next(options);
  }
}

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

/// Detects authentication expiry (`401`) and notifies session listeners.
class SessionErrorInterceptor extends Interceptor {
  SessionErrorInterceptor({required this.onUnauthorized});

  final void Function() onUnauthorized;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      onUnauthorized();
    }
    handler.next(err);
  }
}

/// Debug-only HTTP request/response logger that masks auth headers.
class SafeLoggingInterceptor extends Interceptor {
  SafeLoggingInterceptor({required this.logger});

  final AppLogger logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    logger.debug('--> ${options.method} ${options.uri}', tag: 'HTTP');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    logger.debug(
      '<-- ${response.statusCode} ${response.requestOptions.uri}',
      tag: 'HTTP',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    logger.error(
      '<!! ${err.response?.statusCode ?? 'ERR'} ${err.requestOptions.uri}',
      tag: 'HTTP',
      error: err.message,
    );
    handler.next(err);
  }
}

/// Extracts a human-readable error message from common backend JSON keys.
String? extractApiErrorMessage(Object? data) {
  if (data is! Map) return null;
  const candidateKeys = <String>['error_message', 'message', 'msg', 'error'];
  for (final key in candidateKeys) {
    final value = data[key];
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
  }
  return null;
}

/// Translates [DioException] into a typed [NetworkException] without leaking
/// raw technical transport strings into [NetworkException.message].
NetworkException mapDioException(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return NetworkException(type: NetworkExceptionType.timeout, cause: error);
    case DioExceptionType.cancel:
      return NetworkException(
        type: NetworkExceptionType.cancelled,
        cause: error,
      );
    case DioExceptionType.connectionError:
      return NetworkException(
        type: NetworkExceptionType.noConnection,
        cause: error,
      );
    case DioExceptionType.badResponse:
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;
      final message = extractApiErrorMessage(data);
      String? errorCode;
      if (data is Map) {
        final rawCode = data['code'] ?? data['error_code'];
        if (rawCode != null) {
          errorCode = rawCode.toString();
        }
      }

      final type = switch (statusCode) {
        401 => NetworkExceptionType.unauthorized,
        403 => NetworkExceptionType.forbidden,
        404 => NetworkExceptionType.notFound,
        400 || 422 => NetworkExceptionType.validation,
        != null && >= 500 => NetworkExceptionType.server,
        _ => NetworkExceptionType.unknown,
      };
      return NetworkException(
        type: type,
        statusCode: statusCode,
        errorCode: errorCode,
        message: message,
        cause: error,
      );
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      if (error.error is SocketException) {
        return NetworkException(
          type: NetworkExceptionType.noConnection,
          cause: error,
        );
      }
      return NetworkException(type: NetworkExceptionType.unknown, cause: error);
  }
}
