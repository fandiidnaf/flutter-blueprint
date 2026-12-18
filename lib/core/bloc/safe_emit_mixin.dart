import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

/// Adds [safeEmit] to a [Cubit] so asynchronous handlers never throw
/// `StateError('Cannot emit new states after calling close')` when the widget
/// tree disposes the cubit before an `await` completes.
///
/// Use [safeEmit] alongside explicit `if (isClosed) return;` early returns
/// whenever follow-up work (such as a second async request or local persistence)
/// follows an `await`.
mixin SafeEmitMixin<S> on Cubit<S> {
  /// Emits [nextState] only if this cubit is still open (`!isClosed`).
  @protected
  void safeEmit(S nextState) {
    if (isClosed) return;
    emit(nextState);
  }
}
