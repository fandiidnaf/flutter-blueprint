import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/config/logging_config.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/logging/buffer/log_redactor.dart';
import 'package:flutter_blueprint/core/logging/models/log_level.dart';
import 'package:flutter_blueprint/core/network/dio_error_mapper.dart';
import 'package:flutter_blueprint/core/network/logging/curl_formatter.dart';
import 'package:flutter_blueprint/core/network/logging/stack_trace_cleaner.dart';
import 'package:flutter_blueprint/core/network/request_extra_keys.dart';

/// Dio interceptor providing:
/// - Always-on sanitized in-memory capture (`httpReq`/`httpResp`) for release
///   diagnostics, regardless of console [NetLogMode].
/// - Borderless, copy-friendly terminal/IDE blocks where URL, headers JSON,
///   body JSON, and `cURL` start at column 0 with zero left-margin symbols.
class NetworkLoggingInterceptor extends Interceptor {
  NetworkLoggingInterceptor({
    required this.logger,
    required this.config,
    required this.consoleLoggingEnabled,
  });

  final AppLogger logger;
  final LoggingConfig config;
  final bool consoleLoggingEnabled;

  static const String _extraStartKey = '__netlog_start';
  static const String _extraCorrKey = '__netlog_corr';

  static const JsonEncoder _prettyJson = JsonEncoder.withIndent('  ');

  bool get _shouldPrintConsole =>
      consoleLoggingEnabled && config.netMode != NetLogMode.off;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final corrId = _newCorrelationId();
    options.extra[_extraStartKey] = DateTime.now();
    options.extra[_extraCorrKey] = corrId;
    options.extra[callerStackExtraKey] ??= StackTrace.current;

    final method = options.method.toUpperCase();
    final uri = options.uri.toString();
    final sections = <({String label, String content})>[];

    if (_shouldPrintConsole) {
      sections.add((label: 'ENDPOINT', content: uri));

      if (config.netMode == NetLogMode.full) {
        final rawHeaders = Map<String, dynamic>.from(options.headers);
        final headers = config.redactConsole
            ? LogRedactor.redactHeaders(rawHeaders)
            : rawHeaders;
        sections.add((label: 'REQ HEADERS', content: _formatJson(headers)));

        final formattedBody = _formatRequestBody(options.data);
        if (formattedBody.isNotEmpty) {
          sections.add((label: 'REQ BODY', content: formattedBody));
        }

        if (config.printCurl) {
          sections.add((
            label: 'CURL',
            content: CurlFormatter.format(
              options,
              redact: config.redactConsole,
            ),
          ));
        }
      }
    }

    logger.recordNetworkBlock(
      level: AppLogLevel.debug,
      category: AppLogCategory.httpReq,
      tag: 'HTTP',
      bufferMessage: '$method $uri [corrId=$corrId]',
      bufferDetails: _sanitizeForBuffer(options.data),
      consoleTitle: '[HTTP REQ] $method $uri  [corrId=$corrId]',
      consoleSections: sections,
      printToConsole: _shouldPrintConsole && config.netMode == NetLogMode.full,
    );

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    final durationMs = _elapsedMs(options);
    final corrId = options.extra[_extraCorrKey];
    final method = options.method.toUpperCase();
    final uri = options.uri.toString();
    final status = response.statusCode ?? 200;
    final sizeBytes = _estimateSizeBytes(response.data);
    final isSlow = durationMs != null && durationMs > config.slowMs;
    final isError = status >= 400;
    final isSmall = sizeBytes <= config.bodyLimitBytes;

    final tags = <String>[
      if (isSlow) 'SLOW',
      if (isError) 'ERROR',
      if (isSmall && response.data != null) 'SMALL',
    ];
    final tagSuffix = tags.isEmpty ? '' : ' [${tags.join('][')}]';
    final summaryLine =
        '$status $method $uri  (${durationMs ?? '-'} ms · ${_fmtSize(sizeBytes)})$tagSuffix [corrId=$corrId]';

    final sections = <({String label, String content})>[];
    if (_shouldPrintConsole && config.netMode != NetLogMode.summary) {
      if (config.netMode == NetLogMode.full) {
        final rawHeaders = _flattenHeaders(response.headers.map);
        final headers = config.redactConsole
            ? LogRedactor.redactHeaders(rawHeaders)
            : rawHeaders;
        if (headers.isNotEmpty) {
          sections.add((label: 'RES HEADERS', content: _formatJson(headers)));
        }
      }

      final shouldPrintBody =
          config.netMode == NetLogMode.full ||
          (config.netMode == NetLogMode.smallBodies &&
              (isError || isSlow || isSmall));
      if (shouldPrintBody && response.data != null) {
        final formattedBody = _formatBodyForConsole(response.data);
        if (formattedBody.isNotEmpty) {
          sections.add((label: 'RES BODY', content: formattedBody));
        }
      }
    }

    logger.recordNetworkBlock(
      level: isError ? AppLogLevel.error : AppLogLevel.info,
      category: AppLogCategory.httpResp,
      tag: 'HTTP',
      bufferMessage: '$method $uri -> $status (${durationMs ?? '-'}ms)',
      bufferDetails: _sanitizeForBuffer(response.data),
      consoleTitle: '[HTTP RES] $summaryLine',
      consoleSections: sections,
      printToConsole: _shouldPrintConsole,
      isErrorEvent: isError,
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    final durationMs = _elapsedMs(options);
    final corrId = options.extra[_extraCorrKey];
    final method = options.method.toUpperCase();
    final uri = options.uri.toString();
    final status = err.response?.statusCode ?? 0;
    final statusLabel = status > 0 ? '$status' : err.type.name;
    final serverMessage = extractApiErrorMessage(err.response?.data);
    final sizeBytes = _estimateSizeBytes(err.response?.data);

    final sections = <({String label, String content})>[];
    if (_shouldPrintConsole) {
      sections.add((label: 'ENDPOINT', content: uri));
      sections.add((label: 'REASON', content: _formatCleanReason(err)));
      if (serverMessage != null && serverMessage.isNotEmpty) {
        sections.add((label: 'SERVER MESSAGE', content: serverMessage));
      }

      final callerStack = options.extra[callerStackExtraKey] as StackTrace?;
      final callerOrigin = StackTraceCleaner.formatCallerOrigin(
        callerStack,
        err.stackTrace,
      );
      if (callerOrigin.isNotEmpty) {
        sections.add((label: 'CALLER ORIGIN', content: callerOrigin));
      }

      if (config.netMode == NetLogMode.full) {
        final rawReqHeaders = Map<String, dynamic>.from(options.headers);
        final reqHeaders = config.redactConsole
            ? LogRedactor.redactHeaders(rawReqHeaders)
            : rawReqHeaders;
        sections.add((label: 'REQ HEADERS', content: _formatJson(reqHeaders)));
      }

      if (options.data != null) {
        final reqBody = _formatRequestBody(options.data);
        if (reqBody.isNotEmpty) {
          sections.add((label: 'REQ BODY', content: reqBody));
        }
      }

      final rawRespHeaders = err.response?.headers.map;
      if (rawRespHeaders != null && rawRespHeaders.isNotEmpty) {
        final flattened = _flattenHeaders(rawRespHeaders);
        final respHeaders = config.redactConsole
            ? LogRedactor.redactHeaders(flattened)
            : flattened;
        sections.add((label: 'RES HEADERS', content: _formatJson(respHeaders)));
      }

      if (err.response?.data != null) {
        final respBody = _formatBodyForConsole(err.response!.data);
        if (respBody.isNotEmpty) {
          sections.add((label: 'RES BODY', content: respBody));
        }
      }

      if (config.printCurl) {
        sections.add((
          label: 'CURL',
          content: CurlFormatter.format(options, redact: config.redactConsole),
        ));
      }
    }

    logger.recordNetworkBlock(
      level: AppLogLevel.error,
      category: AppLogCategory.httpResp,
      tag: 'HTTP',
      bufferMessage:
          '$method $uri -> $statusLabel (${durationMs ?? '-'}ms)${serverMessage != null ? ' | $serverMessage' : ''}',
      bufferDetails: _sanitizeForBuffer(
        err.response?.data ?? serverMessage ?? err.message,
      ),
      consoleTitle:
          '[HTTP ERR] $statusLabel $method $uri  (${durationMs ?? '-'} ms · ${_fmtSize(sizeBytes)}) [corrId=$corrId]',
      consoleSections: sections,
      printToConsole: _shouldPrintConsole,
      isErrorEvent: true,
    );

    handler.next(err);
  }

  int? _elapsedMs(RequestOptions options) {
    final start = options.extra[_extraStartKey] as DateTime?;
    if (start == null) return null;
    return DateTime.now().difference(start).inMilliseconds;
  }

  String _formatRequestBody(Object? data) {
    if (data == null) return '';
    if (data is FormData) {
      final fields = <String, String>{};
      for (final f in data.fields) {
        fields[f.key] =
            config.redactConsole &&
                LogRedactor.defaultBodyKeys.contains(f.key.toLowerCase())
            ? LogRedactor.maskValue(f.value)
            : f.value;
      }
      final files = data.files
          .map<Map<String, Object?>>(
            (e) => <String, Object?>{
              'key': e.key,
              'filename': e.value.filename,
              'contentType': e.value.contentType.toString(),
              'length': e.value.length,
            },
          )
          .toList(growable: false);
      return _formatJson(<String, Object?>{'fields': fields, 'files': files});
    }
    return _formatBodyForConsole(data);
  }

  String _formatBodyForConsole(Object? body) {
    if (body == null) return '';
    final sanitized = config.redactConsole
        ? LogRedactor.redactValue(body)
        : body;
    final formatted = _formatJsonOrString(sanitized);
    final shouldTruncate =
        config.netMode != NetLogMode.full && config.bodyLimitBytes > 0;
    if (!shouldTruncate) return formatted;
    return _truncateByBytes(formatted, config.bodyLimitBytes);
  }

  Object? _sanitizeForBuffer(Object? data) {
    if (data == null) return null;
    if (data is FormData) {
      return <String, Object?>{
        'fields': <String, String>{
          for (final f in data.fields) f.key: f.value,
        },
        'files': data.files
            .map<String>((e) => e.value.filename ?? e.key)
            .toList(growable: false),
      };
    }
    return data;
  }

  static Map<String, dynamic> _flattenHeaders(Map<String, List<String>> raw) {
    return <String, dynamic>{
      for (final entry in raw.entries)
        entry.key: entry.value.length == 1
            ? entry.value.first
            : entry.value.join(', '),
    };
  }

  static String _formatJson(Object value) {
    try {
      return _prettyJson.convert(value);
    } catch (_) {
      return value.toString();
    }
  }

  static String _formatJsonOrString(Object? value) {
    if (value == null) return '';
    try {
      if (value is String) {
        final trimmed = value.trim();
        if ((trimmed.startsWith('{') && trimmed.endsWith('}')) ||
            (trimmed.startsWith('[') && trimmed.endsWith(']'))) {
          return _prettyJson.convert(jsonDecode(trimmed));
        }
        return value;
      }
      if (value is Map || value is List) {
        return _prettyJson.convert(value);
      }
      return value.toString();
    } catch (_) {
      return value.toString();
    }
  }

  static String _formatCleanReason(DioException err) {
    return switch (err.type) {
      DioExceptionType.badResponse =>
        'Server returned ${err.response?.statusCode ?? 'bad response'} (${err.type.name})',
      DioExceptionType.connectionTimeout =>
        'Connection timed out after ${err.requestOptions.connectTimeout?.inMilliseconds ?? '-'}ms',
      DioExceptionType.sendTimeout =>
        'Send timed out after ${err.requestOptions.sendTimeout?.inMilliseconds ?? '-'}ms',
      DioExceptionType.receiveTimeout =>
        'Receive timed out after ${err.requestOptions.receiveTimeout?.inMilliseconds ?? '-'}ms',
      DioExceptionType.transformTimeout => 'Transform timed out',
      DioExceptionType.badCertificate => 'Bad SSL certificate',
      DioExceptionType.cancel => 'Request cancelled',
      DioExceptionType.connectionError =>
        'Connection error: ${err.error ?? 'Connection failed'}',
      DioExceptionType.unknown =>
        'Unknown error: ${err.error ?? err.message ?? 'Unknown'}',
    };
  }

  static int _estimateSizeBytes(Object? data) {
    if (data == null) return 0;
    try {
      if (data is String) return utf8.encode(data).length;
      if (data is Map || data is List) {
        return utf8.encode(jsonEncode(data)).length;
      }
      return utf8.encode(data.toString()).length;
    } catch (_) {
      return data.toString().length;
    }
  }

  static String _fmtSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    return '${(kb / 1024).toStringAsFixed(2)} MB';
  }

  static String _truncateByBytes(String input, int maxBytes) {
    final bytes = utf8.encode(input);
    if (bytes.length <= maxBytes) return input;
    final sliced = bytes.sublist(0, maxBytes);
    return '${utf8.decode(sliced, allowMalformed: true)}... (truncated)';
  }

  static String _newCorrelationId() {
    final now = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final rnd = Random().nextInt(1 << 20).toRadixString(36);
    return '${now}_$rnd';
  }
}
