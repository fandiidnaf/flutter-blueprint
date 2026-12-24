import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';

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
///
/// Server `badResponse` messages always take priority over generic fallbacks.
NetworkException mapDioException(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
      return NetworkException(
        type: NetworkExceptionType.connectionTimeout,
        cause: error,
      );
    case DioExceptionType.sendTimeout:
      return NetworkException(
        type: NetworkExceptionType.sendTimeout,
        cause: error,
      );
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return NetworkException(
        type: NetworkExceptionType.receiveTimeout,
        cause: error,
      );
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
    case DioExceptionType.badCertificate:
      return NetworkException(
        type: NetworkExceptionType.badCertificate,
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
