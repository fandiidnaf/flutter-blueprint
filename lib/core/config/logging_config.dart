import 'package:equatable/equatable.dart';

/// Console output destination used when logging is enabled.
enum LogOutputSink {
  /// Prints line-by-line via `debugPrint` so logs appear in `flutter run` CLI,
  /// IDE debug consoles, and Android `logcat`.
  console('console'),

  /// Emits structured VM-service log records via `dart:developer.log`.
  developer('developer'),

  /// Emits to both `debugPrint` and `dart:developer.log`.
  both('both');

  const LogOutputSink(this.value);

  final String value;

  static LogOutputSink fromString(
    String raw, {
    LogOutputSink fallback = LogOutputSink.console,
  }) {
    final normalized = raw.trim().toLowerCase();
    for (final sink in LogOutputSink.values) {
      if (sink.value == normalized) return sink;
    }
    return fallback;
  }
}

/// Verbosity policy for Dio HTTP console logging.
enum NetLogMode {
  /// Suppresses all HTTP console output (in-memory buffer still records).
  off('off'),

  /// Prints single-line request/response summaries without headers or bodies.
  summary('summary'),

  /// Prints summaries plus headers/bodies on errors, slow calls, or small payloads.
  smallBodies('smallBodies'),

  /// Prints full request/response endpoints, headers, bodies, and optional cURL.
  full('full');

  const NetLogMode(this.value);

  final String value;

  static NetLogMode fromString(
    String raw, {
    NetLogMode fallback = NetLogMode.full,
  }) {
    final normalized = raw.trim().toLowerCase();
    for (final mode in NetLogMode.values) {
      if (mode.value.toLowerCase() == normalized) return mode;
    }
    return fallback;
  }
}

/// Compile-time logging & network console configuration derived from `--dart-define`.
class LoggingConfig extends Equatable {
  const LoggingConfig({
    this.output = LogOutputSink.console,
    this.useColor = true,
    this.netMode = NetLogMode.full,
    this.redactConsole = true,
    this.printCurl = true,
    this.bodyLimitBytes = 16384,
    this.slowMs = 800,
  });

  const LoggingConfig.devDefaults()
    : output = LogOutputSink.console,
      useColor = true,
      netMode = NetLogMode.full,
      redactConsole = true,
      printCurl = true,
      bodyLimitBytes = 16384,
      slowMs = 800;

  const LoggingConfig.stagingDefaults()
    : output = LogOutputSink.console,
      useColor = true,
      netMode = NetLogMode.smallBodies,
      redactConsole = true,
      printCurl = true,
      bodyLimitBytes = 8192,
      slowMs = 800;

  const LoggingConfig.prodDefaults()
    : output = LogOutputSink.console,
      useColor = false,
      netMode = NetLogMode.off,
      redactConsole = true,
      printCurl = false,
      bodyLimitBytes = 2048,
      slowMs = 1000;

  /// Resolves [LoggingConfig] from `--dart-define` values with flavor defaults.
  factory LoggingConfig.fromEnvironment({
    required LoggingConfig defaults,
    required bool enableLogging,
  }) {
    const rawOutput = String.fromEnvironment('LOG_OUTPUT');
    const rawNetMode = String.fromEnvironment('NET_LOG_MODE');

    final output = rawOutput.isEmpty
        ? defaults.output
        : LogOutputSink.fromString(rawOutput, fallback: defaults.output);

    final useColor = const bool.hasEnvironment('LOG_COLOR')
        ? const bool.fromEnvironment('LOG_COLOR')
        : defaults.useColor;

    final netMode = !enableLogging
        ? NetLogMode.off
        : (rawNetMode.isEmpty
              ? defaults.netMode
              : NetLogMode.fromString(rawNetMode, fallback: defaults.netMode));

    final redactConsole = const bool.hasEnvironment('NET_LOG_REDACT')
        ? const bool.fromEnvironment('NET_LOG_REDACT')
        : defaults.redactConsole;

    final printCurl = const bool.hasEnvironment('NET_LOG_CURL')
        ? const bool.fromEnvironment('NET_LOG_CURL')
        : defaults.printCurl;

    final bodyLimitBytes = const bool.hasEnvironment('NET_LOG_BODY_LIMIT_BYTES')
        ? const int.fromEnvironment('NET_LOG_BODY_LIMIT_BYTES')
        : defaults.bodyLimitBytes;

    final slowMs = const bool.hasEnvironment('NET_LOG_SLOW_MS')
        ? const int.fromEnvironment('NET_LOG_SLOW_MS')
        : defaults.slowMs;

    return LoggingConfig(
      output: output,
      useColor: useColor,
      netMode: netMode,
      redactConsole: redactConsole,
      printCurl: printCurl,
      bodyLimitBytes: bodyLimitBytes < 0 ? 0 : bodyLimitBytes,
      slowMs: slowMs < 0 ? 0 : slowMs,
    );
  }

  final LogOutputSink output;
  final bool useColor;
  final NetLogMode netMode;
  final bool redactConsole;
  final bool printCurl;
  final int bodyLimitBytes;
  final int slowMs;

  @override
  List<Object?> get props => <Object?>[
    output,
    useColor,
    netMode,
    redactConsole,
    printCurl,
    bodyLimitBytes,
    slowMs,
  ];
}
