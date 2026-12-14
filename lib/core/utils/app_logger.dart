import 'dart:developer' as developer;

/// Lightweight logger gated by [enabled] from [EnvConfig].
class AppLogger {
  const AppLogger({required this.enabled});

  final bool enabled;

  void debug(String message, {String tag = 'APP'}) {
    if (!enabled) return;
    developer.log(message, name: tag);
  }

  void error(
    String message, {
    String tag = 'APP',
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!enabled) return;
    developer.log(
      message,
      name: tag,
      error: error,
      stackTrace: stackTrace,
      level: 1000,
    );
  }
}
