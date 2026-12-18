import 'package:flutter_blueprint/core/logging/app_logger.dart';

/// Lightweight release-safe bridge allowing shared interactive core widgets
/// (such as `AppButton` and `SegmentedTabSwitch`) to log user taps without
/// importing `get_it` or breaking isolated widget tests.
abstract final class AppUserActionTracker {
  static AppLogger? _logger;

  /// Binds [logger] during app bootstrap (`registerCoreModule`).
  static void bind(AppLogger logger) {
    _logger = logger;
  }

  /// Detaches any bound logger (primarily for test teardown).
  static void unbind() {
    _logger = null;
  }

  /// Records a tap/interaction if a logger has been bound; no-op otherwise.
  static void trackTap(
    String label, {
    String source = 'UI',
    Object? details,
  }) {
    final normalized = label.trim();
    if (normalized.isEmpty) return;
    _logger?.action(
      'Tap "$normalized" ($source)',
      details: details,
    );
  }
}
