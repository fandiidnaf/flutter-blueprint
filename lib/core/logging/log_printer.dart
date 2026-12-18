import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter_blueprint/core/config/logging_config.dart';
import 'package:flutter_blueprint/core/logging/models/log_level.dart';

/// Callback type for writing console log lines (injectable in tests).
typedef ConsoleLineWriter = void Function(String line);

/// Formats and emits logs to `debugPrint` (CLI + IDE + Logcat) and/or
/// `dart:developer.log` without drawing left-margin box characters on copyable
/// payloads.
class LogPrinter {
  const LogPrinter({
    required this.config,
    this.consoleWriter,
  });

  final LoggingConfig config;
  final ConsoleLineWriter? consoleWriter;

  static const int _maxChunkLength = 800;
  static const String _ansiReset = '\x1B[0m';
  static const String _ansiDim = '\x1B[90m';
  static const String _ansiCyan = '\x1B[36m';
  static const String _ansiGreen = '\x1B[32m';
  static const String _ansiYellow = '\x1B[33m';
  static const String _ansiRed = '\x1B[31m';
  static const String _ansiMagenta = '\x1B[35m';

  static const String _majorDivider =
      '================================================================';

  bool get _effectiveUseColor =>
      config.useColor && defaultTargetPlatform != TargetPlatform.iOS;

  /// Prints a single-line or compact event log.
  void printEvent({
    required AppLogLevel level,
    required AppLogCategory category,
    required String tag,
    required String message,
    String? route,
    String? details,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final routePart = route != null && route.isNotEmpty ? ' @$route' : '';
    final tagPart = tag.toUpperCase() == category.label.toUpperCase()
        ? ''
        : ' [$tag]';
    final header = '[${category.label}]$tagPart$routePart $message';
    final coloredHeader = _colorize(header, _colorForLevel(level, category));

    final buffer = StringBuffer(coloredHeader);
    if (details != null && details.trim().isNotEmpty) {
      buffer.writeln();
      buffer.write(details);
    }
    if (error != null) {
      buffer.writeln();
      buffer.write(_colorize('Error: $error', _ansiRed));
    }
    if (stackTrace != null) {
      buffer.writeln();
      buffer.write(stackTrace.toString().trimRight());
    }

    _emit(
      buffer.toString(),
      name: tag,
      level: level,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Prints a multi-section borderless block where every payload line under
  /// `---- SECTION ----` starts at column 0 for clean copy-paste.
  void printBlock({
    required AppLogLevel level,
    required String tag,
    required String title,
    required List<({String label, String content})> sections,
  }) {
    final titleColor = _colorForLevel(
      level,
      level.severity >= AppLogLevel.error.severity
          ? AppLogCategory.error
          : AppLogCategory.httpResp,
    );

    final sb = StringBuffer()
      ..writeln(_colorize(_majorDivider, _ansiDim))
      ..writeln(_colorize(title, titleColor));

    for (final section in sections) {
      final trimmed = section.content.trimRight();
      if (trimmed.isEmpty) continue;
      sb
        ..writeln(_colorize('---- ${section.label} ----', _ansiCyan))
        ..writeln(trimmed);
    }

    sb.write(_colorize(_majorDivider, _ansiDim));

    _emit(sb.toString(), name: tag, level: level);
  }

  void _emit(
    String payload, {
    required String name,
    required AppLogLevel level,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (config.output == LogOutputSink.console ||
        config.output == LogOutputSink.both) {
      _writeConsoleLines(payload);
    }

    if (config.output == LogOutputSink.developer ||
        config.output == LogOutputSink.both) {
      developer.log(
        payload,
        name: name,
        level: level.severity >= AppLogLevel.error.severity ? 1000 : 0,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _writeConsoleLines(String payload) {
    final writer = consoleWriter ?? _defaultConsoleWriter;
    for (final rawLine in payload.split('\n')) {
      // Android `flutter_tools` strips `I/flutter (pid):` with `\s*`, which
      // removes leading JSON spaces. Prepending zero-width ANSI reset preserves
      // real ASCII indentation in CLI/IDE consoles when color output is enabled.
      final line =
          _effectiveUseColor &&
              (rawLine.startsWith(' ') || rawLine.startsWith('\t'))
          ? '$_ansiReset$rawLine'
          : rawLine;
      if (line.length <= _maxChunkLength) {
        writer(line);
      } else {
        for (var i = 0; i < line.length; i += _maxChunkLength) {
          final end = (i + _maxChunkLength < line.length)
              ? i + _maxChunkLength
              : line.length;
          writer(line.substring(i, end));
        }
      }
    }
  }

  static void _defaultConsoleWriter(String line) {
    debugPrint(line);
  }

  String _colorize(String text, String ansiColor) {
    if (!_effectiveUseColor || ansiColor.isEmpty) return text;
    return '$ansiColor$text$_ansiReset';
  }

  String _colorForLevel(AppLogLevel level, AppLogCategory category) {
    if (level.severity >= AppLogLevel.error.severity) return _ansiRed;
    if (level == AppLogLevel.warning) return _ansiYellow;
    return switch (category) {
      AppLogCategory.nav => _ansiCyan,
      AppLogCategory.action => _ansiGreen,
      AppLogCategory.bloc => _ansiMagenta,
      AppLogCategory.httpReq => _ansiCyan,
      AppLogCategory.httpResp => _ansiGreen,
      AppLogCategory.error => _ansiRed,
      AppLogCategory.lifecycle || AppLogCategory.general => '',
    };
  }
}
