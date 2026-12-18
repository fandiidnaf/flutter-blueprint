import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Animated dropdown / accordion chevron rotating 180 degrees (`0.0` <-> `0.5`
/// turns) when [isExpanded] changes.
///
/// Respects `MediaQuery.disableAnimationsOf(context)` via
/// [AppMotion.resolveDuration] and defaults to [Icons.keyboard_arrow_down]
/// when [child] is omitted.
class AppAnimatedChevron extends StatelessWidget {
  const AppAnimatedChevron({
    required this.isExpanded,
    this.child,
    this.duration = AppMotion.fast,
    this.curve = AppMotion.standard,
    super.key,
  });

  final bool isExpanded;
  final Widget? child;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = AppMotion.resolveDuration(context, duration);

    return ExcludeSemantics(
      child: AnimatedRotation(
        turns: isExpanded ? 0.5 : 0.0,
        duration: effectiveDuration,
        curve: curve,
        child:
            child ??
            const Icon(
              Icons.keyboard_arrow_down,
              size: AppSpacing.space250,
            ),
      ),
    );
  }
}
