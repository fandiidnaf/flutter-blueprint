import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Tactile press-scale feedback wrapper that preserves pointer/gesture handling
/// and never delays tap execution.
///
/// Respects `MediaQuery.disableAnimationsOf(context)` and disables scaling
/// automatically when [enabled] is `false`.
class AppAnimatedPress extends StatefulWidget {
  const AppAnimatedPress({
    required this.child,
    this.enabled = true,
    this.scale = AppMotion.pressScale,
    super.key,
  });

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<AppAnimatedPress> createState() => _AppAnimatedPressState();
}

class _AppAnimatedPressState extends State<AppAnimatedPress> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _isPressed == value) return;
    setState(() {
      _isPressed = value;
    });
  }

  @override
  void didUpdateWidget(covariant AppAnimatedPress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _isPressed) {
      _isPressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = AppMotion.isReducedMotion(context);
    final duration = AppMotion.resolveDuration(context, AppMotion.fast);
    final targetScale =
        widget.enabled && _isPressed && !reducedMotion ? widget.scale : 1.0;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: targetScale,
        duration: duration,
        curve: AppMotion.standard,
        child: widget.child,
      ),
    );
  }
}

@AppPreview(
  group: 'Core Motion',
  name: 'AppAnimatedPress',
  size: Size(240, 100),
)
Widget previewAppAnimatedPress() {
  return Center(
    child: AppAnimatedPress(
      child: FilledButton(
        onPressed: () {},
        child: const Text('Press Me'),
      ),
    ),
  );
}
