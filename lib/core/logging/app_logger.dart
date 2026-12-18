import 'package:flutter/foundation.dart';
import 'package:flutter_blueprint/core/config/logging_config.dart';
import 'package:flutter_blueprint/core/logging/buffer/app_log_buffer.dart';
import 'package:flutter_blueprint/core/logging/log_printer.dart';
import 'package:flutter_blueprint/core/logging/models/log_level.dart';

/// Centralized application logger supporting:
/// - Environment-gated console output (`debugPrint` by default so `flutter run`
///   CLI, IDE consoles, and Android `logcat` all show logs consistently).
/// - Unconditional in-memory retention of redacted events in [buffer] across
///   both debug and release builds.
/// - Structured user-journey tracking (`nav`, `action`, `bloc`) and copy-friendly
///   borderless multi-section output (`printBlock`).
class AppLogger {
  const AppLogger({
    required this.enabled,
    this.config = const LoggingConfig(),
    this.buffer,
    this.printer,
  });

  final bool enabled;
  final LoggingConfig config;
  final ILogBuffer? buffer;
  final LogPrinter? printer;

  LogPrinter get _effectivePrinter => printer ?? LogPrinter(config: config);

  /// Updates the active route/screen context in [buffer].
  void setCurrentRoute(String? route) {
    buffer?.setCurrentRoute(route);
  }

  /// Active route/screen currently tracked by [buffer], if attached.
  String? get currentRoute => buffer?.currentRoute;

  void verbose(
    String message, {
    String tag = 'APP',
    Object? details,
  }) {
    _log(
      level: AppLogLevel.verbose,
      category: AppLogCategory.general,
      tag: tag,
      message: message,
      details: details,
    );
  }

  void debug(
    String message, {
    String tag = 'APP',
    Object? details,
  }) {
    _log(
      level: AppLogLevel.debug,
      category: AppLogCategory.general,
      tag: tag,
      message: message,
      details: details,
    );
  }

  void info(
    String message, {
    String tag = 'APP',
    Object? details,
  }) {
    _log(
      level: AppLogLevel.info,
      category: AppLogCategory.general,
      tag: tag,
      message: message,
      details: details,
    );
  }

  void warning(
    String message, {
    String tag = 'APP',
    Object? details,
  }) {
    _log(
      level: AppLogLevel.warning,
      category: AppLogCategory.general,
      tag: tag,
      message: message,
      details: details,
    );
  }

  void error(
    String message, {
    String tag = 'APP',
    Object? error,
    StackTrace? stackTrace,
    Object? details,
  }) {
    _log(
      level: AppLogLevel.error,
      category: AppLogCategory.error,
      tag: tag,
      message: message,
      details: details,
      error: error,
      stackTrace: stackTrace,
      isErrorEvent: true,
    );
  }

  void fatal(
    String message, {
    String tag = 'APP',
    Object? error,
    StackTrace? stackTrace,
    Object? details,
  }) {
    _log(
      level: AppLogLevel.fatal,
      category: AppLogCategory.error,
      tag: tag,
      message: message,
      details: details,
      error: error,
      stackTrace: stackTrace,
      isErrorEvent: true,
    );
  }

  /// Records a page navigation or shell tab switch and updates [currentRoute].
  void nav(
    String route, {
    String tag = 'NAV',
    String? action,
    Object? details,
  }) {
    buffer?.setCurrentRoute(route);
    final message = action != null && action.isNotEmpty
        ? '$action -> $route'
        : 'Screen: $route';
    _log(
      level: AppLogLevel.info,
      category: AppLogCategory.nav,
      tag: tag,
      message: message,
      route: route,
      details: details,
    );
  }

  /// Records a user interaction (button tap, tab toggle, card click).
  void action(
    String actionName, {
    String tag = 'ACTION',
    Object? details,
  }) {
    _log(
      level: AppLogLevel.info,
      category: AppLogCategory.action,
      tag: tag,
      message: actionName,
      details: details,
    );
  }

  /// Records a Bloc/Cubit intent or state change.
  void bloc(
    String message, {
    String tag = 'BLOC',
    AppLogLevel level = AppLogLevel.debug,
    Object? details,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      level: level,
      category: AppLogCategory.bloc,
      tag: tag,
      message: message,
      details: details,
      error: error,
      stackTrace: stackTrace,
      isErrorEvent: level.severity >= AppLogLevel.error.severity,
    );
  }

  /// Records an HTTP event in [buffer] and optionally prints a borderless
  /// copy-friendly block to console when [printToConsole] is `true`.
  void recordNetworkBlock({
    required AppLogLevel level,
    required AppLogCategory category,
    required String tag,
    required String bufferMessage,
    required Object? bufferDetails,
    required String consoleTitle,
    required List<({String label, String content})> consoleSections,
    required bool printToConsole,
    bool isErrorEvent = false,
  }) {
    buffer?.add(
      level: level,
      category: category,
      tag: tag,
      message: bufferMessage,
      details: bufferDetails,
      isErrorEvent: isErrorEvent,
    );

    if (!printToConsole) return;
    _effectivePrinter.printBlock(
      level: level,
      tag: tag,
      title: consoleTitle,
      sections: consoleSections,
    );
  }

  bool _shouldPrint(AppLogLevel level) {
    if (enabled) return true;
    return kDebugMode && level.severity >= AppLogLevel.warning.severity;
  }

  void _log({
    required AppLogLevel level,
    required AppLogCategory category,
    required String tag,
    required String message,
    String? route,
    Object? details,
    Object? error,
    StackTrace? stackTrace,
    bool isErrorEvent = false,
  }) {
    final bufferDetails = error != null
        ? (details != null ? '$details | error=$error' : 'error=$error')
        : details;

    buffer?.add(
      level: level,
      category: category,
      tag: tag,
      message: message,
      route: route,
      details: bufferDetails,
      isErrorEvent: isErrorEvent,
    );

    if (!_shouldPrint(level)) return;

    _effectivePrinter.printEvent(
      level: level,
      category: category,
      tag: tag,
      message: message,
      route: route ?? buffer?.currentRoute,
      details: details?.toString(),
      error: error,
      stackTrace: stackTrace,
    );
  }
}
