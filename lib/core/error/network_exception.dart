/// Typed exception thrown by remote and local datasources before repository mapping.
enum NetworkExceptionType {
  noConnection,
  connectionTimeout,
  sendTimeout,
  receiveTimeout,
  badCertificate,
  unauthorized,
  forbidden,
  notFound,
  validation,
  server,
  cancelled,
  parse,
  unknown,
}

/// Exception raised by `data/datasource` or DTO parsing on transport, HTTP, or
/// schema-mismatch errors.
///
/// [message] is reserved for user-safe backend messages; developer-only
/// diagnostics (such as field/type mismatches) belong in [debugDetail].
class NetworkException implements Exception {
  const NetworkException({
    required this.type,
    this.message,
    this.statusCode,
    this.errorCode,
    this.debugDetail,
    this.cause,
  });

  final NetworkExceptionType type;
  final String? message;
  final int? statusCode;
  final String? errorCode;
  final String? debugDetail;
  final Object? cause;

  @override
  String toString() =>
      'NetworkException(type: $type, statusCode: $statusCode, errorCode: $errorCode, debugDetail: $debugDetail, message: $message)';
}
