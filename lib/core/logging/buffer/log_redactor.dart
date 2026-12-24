import 'dart:convert';

/// Masks sensitive headers, JSON keys, and strings before console printing or
/// in-memory log buffer retention.
abstract final class LogRedactor {
  static const Set<String> defaultHeaderKeys = <String>{
    'authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
    'x-auth-token',
    'x-access-token',
    'x-device-session',
  };

  static const Set<String> defaultBodyKeys = <String>{
    'password',
    'password_old',
    'password_confirm',
    'password_confirmation',
    'current_password',
    'new_password',
    'token',
    'access_token',
    'refresh_token',
    'id_token',
    'fcm_token',
    'fcm_id',
    'otp',
    'pin',
    'pin_old',
    'pin_confirm',
    'user_pin',
    'secret',
    'client_secret',
    'authorization',
    'x-api-key',
    'x-device-session',
    'session',
    'idcard',
  };

  /// Returns a shallow-copied header map with sensitive header values masked.
  static Map<String, dynamic> redactHeaders(
    Map<String, dynamic> headers, {
    Set<String> headerKeys = defaultHeaderKeys,
  }) {
    final result = <String, dynamic>{};
    headers.forEach((key, value) {
      if (headerKeys.contains(key.toLowerCase())) {
        result[key] = maskValue(value);
      } else {
        result[key] = value;
      }
    });
    return result;
  }

  /// Recursively masks sensitive keys inside maps, lists, or JSON strings.
  static dynamic redactValue(
    dynamic value, {
    Set<String> bodyKeys = defaultBodyKeys,
  }) {
    if (value == null) return null;
    if (value is Map) {
      return _redactMap(value, bodyKeys: bodyKeys);
    }
    if (value is List) {
      return _redactList(value, bodyKeys: bodyKeys);
    }
    if (value is String) {
      return redactJsonString(value, bodyKeys: bodyKeys);
    }
    return value;
  }

  /// Parses JSON-like strings and masks sensitive keys, preserving original text
  /// when [raw] is not valid JSON.
  static String redactJsonString(
    String raw, {
    Set<String> bodyKeys = defaultBodyKeys,
  }) {
    final trimmed = raw.trim();
    final isJsonObject = trimmed.startsWith('{') && trimmed.endsWith('}');
    final isJsonArray = trimmed.startsWith('[') && trimmed.endsWith(']');
    if (!isJsonObject && !isJsonArray) {
      return raw;
    }
    try {
      final decoded = jsonDecode(trimmed);
      final redacted = redactValue(decoded, bodyKeys: bodyKeys);
      return jsonEncode(redacted);
    } catch (_) {
      return raw;
    }
  }

  /// Masks a single scalar or list value while keeping minimal debug context.
  static String maskValue(dynamic value) {
    final raw = switch (value) {
      List() => value.join(', '),
      null => '',
      _ => value.toString(),
    };
    if (raw.isEmpty) return '';
    if (raw.length <= 6) return '***';
    return '${raw.substring(0, 3)}***${raw.substring(raw.length - 3)}';
  }

  static Map<String, dynamic> _redactMap(
    Map<dynamic, dynamic> data, {
    required Set<String> bodyKeys,
  }) {
    final result = <String, dynamic>{};
    data.forEach((rawKey, value) {
      final key = rawKey.toString();
      if (bodyKeys.contains(key.toLowerCase())) {
        result[key] = maskValue(value);
      } else {
        result[key] = redactValue(value, bodyKeys: bodyKeys);
      }
    });
    return result;
  }

  static List<dynamic> _redactList(
    List<dynamic> list, {
    required Set<String> bodyKeys,
  }) {
    return list
        .map<dynamic>((entry) => redactValue(entry, bodyKeys: bodyKeys))
        .toList(growable: false);
  }
}
