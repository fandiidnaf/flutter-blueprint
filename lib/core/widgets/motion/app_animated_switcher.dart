import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Visual transition style for [AppAnimatedSwitcher].
enum AppSwitcherStyle { fade, fadeSlide, fadeScale }

/// Snappy, reduced-motion-aware [AnimatedSwitcher] wrapper using [AppMotion] tokens.
///
/// Automatically collapses duration to [Duration.zero] when
/// `MediaQuery.disableAnimationsOf(context)` is `true`.
class AppAnimatedSwitcher extends StatelessWidget {
  const AppAnimatedSwitcher({
    required this.child,
    this.duration,
    this.style = AppSwitcherStyle.fadeSlide,
    this.alignment = Alignment.center,
    super.key,
  });

  final Widget child;
  final Duration? duration;
  final AppSwitcherStyle style;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = AppMotion.isReducedMotion(context);
    final resolvedDuration = AppMotion.resolveDuration(
      context,
      duration ?? AppMotion.medium,
    );

    return AnimatedSwitcher(
      duration: resolvedDuration,
      reverseDuration: resolvedDuration,
      switchInCurve: AppMotion.decelerate,
      switchOutCurve: AppMotion.accelerate,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: alignment,
          children: <Widget>[
            ...previousChildren,
            ?currentChild,
          ],
        );
      },
      transitionBuilder: (child, animation) {
        if (reducedMotion) {
          return child;
        }
        return switch (style) {
          AppSwitcherStyle.fade => FadeTransition(
            opacity: animation,
            child: child,
          ),
          AppSwitcherStyle.fadeSlide => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: AppMotion.entranceOffset,
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          AppSwitcherStyle.fadeScale => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(
                begin: AppMotion.popStartScale,
                end: 1.0,
              ).animate(animation),
              child: child,
            ),
          ),
        };
      },
      child: child,
    );
  }
}

@AppPreview(
  group: 'Core Motion',
  name: 'AppAnimatedSwitcher',
  size: Size(280, 120),
)
Widget previewAppAnimatedSwitcher() {
  return const Center(
    child: AppAnimatedSwitcher(
      child: Text('Status: Ready', key: ValueKey<String>('ready')),
    ),
  );
}
