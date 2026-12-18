/// Filters and cleans Dart stack traces for HTTP error diagnostics,
/// stripping framework/Dio noise and highlighting `package:flutter_blueprint/` callers.
abstract final class StackTraceCleaner {
  static const String _appPackagePrefix = 'package:flutter_blueprint/';

  static const List<String> _ignoredPatterns = <String>[
    'package:dio/',
    'package:flutter/',
    'package:flutter_test/',
    'package:test_api/',
    'package:stack_trace/',
    'dart:async/',
    'dart:async-patch/',
    'dart:core/',
    'dart:isolate/',
    'dart:isolate-patch/',
    'dart:ui/',
    'package:flutter_blueprint/core/network/',
  ];

  /// Extracts up to [maxFrames] application call frames from [stackTrace].
  static List<String> extractAppFrames(
    StackTrace? stackTrace, {
    int maxFrames = 6,
  }) {
    if (stackTrace == null) return const <String>[];
    final lines = stackTrace.toString().split('\n');
    final frames = <String>[];

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      final isAppFrame =
          line.contains(_appPackagePrefix) || line.contains('test/');
      final isIgnored = _ignoredPatterns.any(line.contains);
      if (isAppFrame && !isIgnored) {
        final formatted = _formatFrame(line);
        if (formatted.isNotEmpty && !frames.contains(formatted)) {
          frames.add(formatted);
          if (frames.length >= maxFrames) break;
        }
      }
    }

    if (frames.isEmpty) {
      for (final rawLine in lines) {
        final line = rawLine.trim();
        if (line.isEmpty || line.contains('<asynchronous suspension>')) {
          continue;
        }
        if (!_ignoredPatterns.any(line.contains)) {
          frames.add(_formatFrame(line));
          if (frames.length >= 3) break;
        }
      }
    }

    return frames;
  }

  /// Combines request-dispatch [callerStack] and Dio [errorStack] into readable
  /// multi-line caller frames.
  static String formatCallerOrigin(
    StackTrace? callerStack, [
    StackTrace? errorStack,
  ]) {
    final frames = <String>{};
    if (callerStack != null) {
      frames.addAll(extractAppFrames(callerStack));
    }
    if (frames.length < 3 && errorStack != null) {
      frames.addAll(extractAppFrames(errorStack));
    }
    return frames.join('\n');
  }

  static String _formatFrame(String line) {
    var formatted = line.replaceFirst(RegExp(r'^#\d+\s+'), '  -> ');
    formatted = formatted.replaceAll(_appPackagePrefix, 'lib/');
    return formatted;
  }
}
