import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/logging/models/log_fields_convertible.dart';
import 'package:flutter_blueprint/l10n/gen/app_localizations.dart';

/// Domain-level failure category returned inside `Either<AppFailure, T>`.
enum AppFailureType {
  network,
  timeout,
  connectionTimeout,
  sendTimeout,
  receiveTimeout,
  badCertificate,
  cancelled,
  unauthorized,
  forbidden,
  notFound,
  validation,
  server,
  parse,
  unexpected,
}

/// Pure-Dart domain failure model decoupled from Dio/HTTP details.
class AppFailure extends Equatable implements LogFieldsConvertible {
  const AppFailure({
    required this.type,
    this.message,
    this.code,
    this.statusCode,
    this.debugDetail,
  });

  static const String dataFormatCode = 'DATA_FORMAT';

  const AppFailure.network({String? message})
    : this(type: AppFailureType.network, message: message);

  const AppFailure.timeout({String? message})
    : this(type: AppFailureType.timeout, message: message);

  const AppFailure.connectionTimeout({String? message})
    : this(type: AppFailureType.connectionTimeout, message: message);

  const AppFailure.sendTimeout({String? message})
    : this(type: AppFailureType.sendTimeout, message: message);

  const AppFailure.receiveTimeout({String? message})
    : this(type: AppFailureType.receiveTimeout, message: message);

  const AppFailure.badCertificate({String? message})
    : this(type: AppFailureType.badCertificate, message: message);

  const AppFailure.cancelled({String? message})
    : this(type: AppFailureType.cancelled, message: message);

  const AppFailure.unauthorized({String? message})
    : this(
        type: AppFailureType.unauthorized,
        message: message,
        statusCode: 401,
      );

  const AppFailure.forbidden({String? message})
    : this(type: AppFailureType.forbidden, message: message, statusCode: 403);

  const AppFailure.notFound({String? message})
    : this(type: AppFailureType.notFound, message: message, statusCode: 404);

  const AppFailure.validation({String? message, String? code, int? statusCode})
    : this(
        type: AppFailureType.validation,
        message: message,
        code: code,
        statusCode: statusCode,
      );

  const AppFailure.server({String? message, String? code, int? statusCode})
    : this(
        type: AppFailureType.server,
        message: message,
        code: code,
        statusCode: statusCode,
      );

  const AppFailure.parse({
    String? message,
    String? code = dataFormatCode,
    String? debugDetail,
  }) : this(
         type: AppFailureType.parse,
         message: message,
         code: code,
         debugDetail: debugDetail,
       );

  const AppFailure.unexpected({String? message})
    : this(type: AppFailureType.unexpected, message: message);

  /// Maps a [NetworkException] thrown by a datasource into a domain [AppFailure].
  factory AppFailure.fromNetworkException(NetworkException error) {
    return switch (error.type) {
      NetworkExceptionType.noConnection => AppFailure.network(
        message: error.message,
      ),
      NetworkExceptionType.connectionTimeout => AppFailure.connectionTimeout(
        message: error.message,
      ),
      NetworkExceptionType.sendTimeout => AppFailure.sendTimeout(
        message: error.message,
      ),
      NetworkExceptionType.receiveTimeout => AppFailure.receiveTimeout(
        message: error.message,
      ),
      NetworkExceptionType.badCertificate => AppFailure.badCertificate(
        message: error.message,
      ),
      NetworkExceptionType.cancelled => AppFailure.cancelled(
        message: error.message,
      ),
      NetworkExceptionType.unauthorized => AppFailure.unauthorized(
        message: error.message,
      ),
      NetworkExceptionType.forbidden => AppFailure.forbidden(
        message: error.message,
      ),
      NetworkExceptionType.notFound => AppFailure.notFound(
        message: error.message,
      ),
      NetworkExceptionType.validation => AppFailure.validation(
        message: error.message,
        code: error.errorCode,
        statusCode: error.statusCode,
      ),
      NetworkExceptionType.server => AppFailure.server(
        message: error.message,
        code: error.errorCode,
        statusCode: error.statusCode,
      ),
      NetworkExceptionType.parse => AppFailure.parse(
        message: error.message,
        code: error.errorCode ?? dataFormatCode,
        debugDetail: error.debugDetail,
      ),
      NetworkExceptionType.unknown => AppFailure.unexpected(
        message: error.message,
      ),
    };
  }

  final AppFailureType type;
  final String? message;
  final String? code;
  final int? statusCode;
  final String? debugDetail;

  /// Whether this failure stems from client connectivity rather than server rejection.
  bool get isClientNetworkIssue => switch (type) {
    AppFailureType.network || AppFailureType.connectionTimeout => true,
    _ => false,
  };

  /// Whether this failure represents a timeout phase.
  bool get isTimeout => switch (type) {
    AppFailureType.timeout ||
    AppFailureType.connectionTimeout ||
    AppFailureType.sendTimeout ||
    AppFailureType.receiveTimeout => true,
    _ => false,
  };

  /// Short user-facing reference code for support reporting when available.
  String? get displayCode {
    final trimmed = code?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      return trimmed;
    }
    if (type == AppFailureType.parse) {
      return dataFormatCode;
    }
    return null;
  }

  /// Resolves a user-friendly localized message using [AppLocalizations].
  /// Server messages (when provided) always take priority over generic fallbacks.
  String toLocalizedMessage(AppLocalizations l10n) {
    final raw = message?.trim();
    if (raw != null && raw.isNotEmpty) {
      return raw;
    }
    return switch (type) {
      AppFailureType.network => l10n.errorNetwork,
      AppFailureType.timeout => l10n.errorTimeout,
      AppFailureType.connectionTimeout => l10n.errorConnectionTimeout,
      AppFailureType.sendTimeout => l10n.errorSendTimeout,
      AppFailureType.receiveTimeout => l10n.errorReceiveTimeout,
      AppFailureType.badCertificate => l10n.errorBadCertificate,
      AppFailureType.cancelled => l10n.errorCancelled,
      AppFailureType.unauthorized => l10n.errorUnauthorized,
      AppFailureType.forbidden => l10n.errorForbidden,
      AppFailureType.notFound => l10n.errorNotFound,
      AppFailureType.server => l10n.errorServer,
      AppFailureType.parse => l10n.errorDataFormat,
      AppFailureType.validation ||
      AppFailureType.unexpected => l10n.errorUnexpected,
    };
  }

  @override
  Map<String, Object?> toLogFields() => <String, Object?>{
    'type': type.name,
    if (message != null && message!.trim().isNotEmpty) 'message': message,
    if (code != null && code!.trim().isNotEmpty) 'code': code,
    if (statusCode != null) 'statusCode': statusCode,
    if (debugDetail != null && debugDetail!.trim().isNotEmpty)
      'debugDetail': debugDetail,
  };

  @override
  String toString() {
    final fields = toLogFields().entries
        .map((e) => '${e.key}: ${e.value}')
        .join(', ');
    return 'AppFailure($fields)';
  }

  @override
  List<Object?> get props => <Object?>[
    type,
    message,
    code,
    statusCode,
    debugDetail,
  ];
}
