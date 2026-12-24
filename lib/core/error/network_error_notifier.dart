import 'dart:async';

import 'package:flutter_blueprint/core/error/app_failure.dart';

/// Singleton broadcast notifier surfacing unguarded or background network
/// failures (e.g., timeouts, offline errors, unexpected 5xx) to a single root
/// listener (`BlueprintApp` -> `AppToast.showFailure`).
///
/// Deduplicates repeated failures with the same [AppFailureType] and message
/// within [dedupeWindow] so bursts of concurrent requests never spam toasts.
class NetworkErrorNotifier {
  NetworkErrorNotifier({
    this.dedupeWindow = const Duration(seconds: 3),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration dedupeWindow;
  final DateTime Function() _clock;
  final StreamController<AppFailure> _controller =
      StreamController<AppFailure>.broadcast();

  String? _lastKey;
  DateTime? _lastEmittedAt;
  bool _disposed = false;

  /// Broadcast stream of deduplicated [AppFailure] notifications.
  Stream<AppFailure> get stream => _controller.stream;

  /// Emits [failure] unless an identical failure was emitted within [dedupeWindow].
  void notify(AppFailure failure) {
    if (_disposed || _controller.isClosed) return;
    final key =
        '${failure.type.name}:${failure.statusCode ?? ''}:${failure.message ?? ''}';
    final now = _clock();
    if (_lastKey == key &&
        _lastEmittedAt != null &&
        now.difference(_lastEmittedAt!) < dedupeWindow) {
      return;
    }
    _lastKey = key;
    _lastEmittedAt = now;
    _controller.add(failure);
  }

  /// Releases the underlying stream controller.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _controller.close();
  }
}
