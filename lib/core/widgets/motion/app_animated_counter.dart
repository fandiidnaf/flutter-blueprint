import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Smoothly tweens numeric values (e.g., totals, balances, item counts) using
/// [AppMotion] tokens while respecting `MediaQuery.disableAnimationsOf(context)`.
class AppAnimatedCounter extends StatelessWidget {
  const AppAnimatedCounter({
    required this.value,
    required this.builder,
    this.duration,
    this.curve = AppMotion.decelerate,
    super.key,
  });

  final num value;
  final Widget Function(BuildContext context, double animatedValue) builder;
  final Duration? duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final resolvedDuration = AppMotion.resolveDuration(
      context,
      duration ?? AppMotion.slow,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: resolvedDuration,
      curve: curve,
      builder: (context, animatedValue, _) => builder(context, animatedValue),
    );
  }
}

@AppPreview(
  group: 'Core Motion',
  name: 'AppAnimatedCounter',
  size: Size(240, 80),
)
Widget previewAppAnimatedCounter() {
  return Center(
    child: AppAnimatedCounter(
      value: 1500,
      builder: (context, value) => Text('${value.round()}'),
    ),
  );
}
