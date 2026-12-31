import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/utils/json_parser.dart';

/// Shared parser for the standard JSON backend envelope
/// (`{ "status": "success | error", "data": ..., "error_message": "..." }`).
///
/// Adapt [status] / [data] / [error_message] keys if your backend uses a
/// different envelope schema.
abstract final class ApiEnvelope {
  static dynamic unwrap(Object? responseData) {
    final body = asMap(responseData);
    final status = JsonParser.optionalString(body, 'status');
    if (status == 'error') {
      final rawMessage = JsonParser.optionalString(body, 'error_message')?.trim();
      throw NetworkException(
        type: NetworkExceptionType.validation,
        message: (rawMessage != null && rawMessage.isNotEmpty)
            ? rawMessage
            : null,
      );
    }
    return body['data'];
  }

  /// Unwraps the envelope and asserts that `data` is a JSON object.
  static Map<String, dynamic> unwrapMap(Object? responseData) {
    return asMap(unwrap(responseData));
  }

  static Map<String, dynamic> asMap(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((key, value) => MapEntry<String, dynamic>('$key', value));
    }
    throw const NetworkException(
      type: NetworkExceptionType.parse,
      errorCode: 'DATA_FORMAT',
      debugDetail: 'Expected JSON object in response.',
    );
  }
}
