import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Descriptor pairing a form field or non-input validation section [key] with
/// its current error state and optional editable [focusNode].
class FormErrorTarget {
  const FormErrorTarget({
    required this.hasError,
    required this.key,
    this.focusNode,
  });

  final bool hasError;
  final GlobalKey key;
  final FocusNode? focusNode;
}

/// Reveals the first invalid form section inside its enclosing [Scrollable]
/// only when that widget is currently outside the visible viewport, then
/// optionally focuses its editable input.
abstract final class FormErrorScrollHelper {
  /// Default vertical alignment within the viewport (`10%` from top edge).
  static const double defaultAlignment = 0.1;

  /// Schedules [scrollToFirstErrorIfNeeded] after the current frame finishes
  /// laying out newly revealed validation error messages.
  static void scheduleScrollToFirstError(
    List<FormErrorTarget> targets, {
    ScrollController? scrollController,
    double alignment = defaultAlignment,
    Duration duration = AppMotion.slow,
    Curve curve = AppMotion.decelerate,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        scrollToFirstErrorIfNeeded(
          targets,
          scrollController: scrollController,
          alignment: alignment,
          duration: duration,
          curve: curve,
        ),
      );
    });
  }

  /// Scrolls smoothly to the first entry in [targets] where [FormErrorTarget.hasError]
  /// is `true`, skipping scroll if the target is already completely visible in
  /// the viewport.
  static Future<void> scrollToFirstErrorIfNeeded(
    List<FormErrorTarget> targets, {
    ScrollController? scrollController,
    double alignment = defaultAlignment,
    Duration duration = AppMotion.slow,
    Curve curve = AppMotion.decelerate,
  }) async {
    FormErrorTarget? firstError;
    var firstErrorIndex = -1;
    for (var i = 0; i < targets.length; i++) {
      if (targets[i].hasError) {
        firstError = targets[i];
        firstErrorIndex = i;
        break;
      }
    }
    if (firstError == null) return;

    var targetContext = firstError.key.currentContext;
    if (targetContext == null &&
        scrollController != null &&
        scrollController.hasClients) {
      final position = scrollController.position;
      final estimatedOffset = _estimateTargetScrollOffset(
        targets: targets,
        targetIndex: firstErrorIndex,
        position: position,
      );
      if (estimatedOffset != null) {
        final navCtx = position.context.notificationContext;
        final effectiveDuration = navCtx != null
            ? AppMotion.resolveDuration(navCtx, duration)
            : duration;
        if (effectiveDuration == Duration.zero) {
          scrollController.jumpTo(estimatedOffset);
        } else {
          await scrollController.animateTo(
            estimatedOffset,
            duration: effectiveDuration,
            curve: curve,
          );
        }
        await WidgetsBinding.instance.endOfFrame;
        targetContext = firstError.key.currentContext;
      }
    }

    if (targetContext == null || !targetContext.mounted) return;

    if (!isFullyVisibleInViewport(targetContext)) {
      await Scrollable.ensureVisible(
        targetContext,
        alignment: alignment,
        duration: AppMotion.resolveDuration(targetContext, duration),
        curve: curve,
      );
    }

    if (!targetContext.mounted) return;
    final focusNode = firstError.focusNode;
    if (focusNode != null && focusNode.canRequestFocus) {
      focusNode.requestFocus();
    }
  }

  static double? _estimateTargetScrollOffset({
    required List<FormErrorTarget> targets,
    required int targetIndex,
    required ScrollPosition position,
  }) {
    for (var i = 0; i < targets.length; i++) {
      if (targets[i].key.currentContext != null) {
        return i > targetIndex
            ? position.minScrollExtent
            : position.maxScrollExtent;
      }
    }
    return targetIndex == 0 ? position.minScrollExtent : position.maxScrollExtent;
  }

  /// True when [targetContext]'s render box already lies completely inside its
  /// nearest enclosing [Scrollable] viewport.
  static bool isFullyVisibleInViewport(BuildContext targetContext) {
    final renderObject = targetContext.findRenderObject();
    if (renderObject == null || !renderObject.attached) return true;

    final viewport = RenderAbstractViewport.maybeOf(renderObject);
    final scrollable = Scrollable.maybeOf(targetContext);
    if (viewport == null ||
        scrollable == null ||
        !scrollable.position.hasPixels) {
      return true;
    }

    final pixels = scrollable.position.pixels;
    final revealTop = viewport.getOffsetToReveal(renderObject, 0.0).offset;
    final revealBottom = viewport.getOffsetToReveal(renderObject, 1.0).offset;
    const epsilon = 0.5;

    if (revealBottom <= revealTop) {
      return pixels >= revealBottom - epsilon && pixels <= revealTop + epsilon;
    }

    return pixels >= revealTop - epsilon && pixels <= revealBottom + epsilon;
  }
}
