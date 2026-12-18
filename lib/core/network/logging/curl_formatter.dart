import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/logging/buffer/log_redactor.dart';

/// Builds a copy-ready single-line `cURL` command from Dio [RequestOptions].
abstract final class CurlFormatter {
  /// Formats [options] as a shell-safe `curl` command, optionally masking
  /// sensitive headers and body keys when [redact] is `true`.
  static String format(
    RequestOptions options, {
    bool redact = true,
  }) {
    final parts = <String>['curl', '-X', options.method.toUpperCase()];

    final rawHeaders = Map<String, dynamic>.from(options.headers);
    final headers = redact ? LogRedactor.redactHeaders(rawHeaders) : rawHeaders;
    headers.forEach((key, value) {
      final resolved = value is List ? value.join(', ') : value?.toString();
      if (resolved == null || resolved.isEmpty) return;
      parts.add('-H');
      parts.add(_shellQuote('$key: $resolved'));
    });

    final data = options.data;
    if (data != null) {
      if (data is FormData) {
        for (final field in data.fields) {
          final safeValue =
              redact &&
                  LogRedactor.defaultBodyKeys.contains(field.key.toLowerCase())
              ? LogRedactor.maskValue(field.value)
              : field.value;
          parts.add('-F');
          parts.add(_shellQuote('${field.key}=$safeValue'));
        }
        for (final file in data.files) {
          final filename = file.value.filename ?? 'upload';
          parts.add('-F');
          parts.add(_shellQuote('${file.key}=@$filename'));
        }
      } else {
        final safeData = redact ? LogRedactor.redactValue(data) : data;
        final encoded = (safeData is Map || safeData is List)
            ? jsonEncode(safeData)
            : safeData.toString();
        parts.add('-d');
        parts.add(_shellQuote(encoded));
      }
    }

    parts.add(_shellQuote(options.uri.toString()));
    return parts.join(' ');
  }

  static String _shellQuote(String value) {
    final escaped = value.replaceAll("'", r"'\''");
    return "'$escaped'";
  }
}
