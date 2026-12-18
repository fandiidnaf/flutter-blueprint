import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';

/// Animated shimmer sweep for loading placeholders.
///
/// Wraps [child] in a [ShaderMask] driven by an [AnimationController] using a
/// moving base/highlight/base gradient (`BlendMode.srcATop`) so only the opaque
/// placeholder shapes shimmer. When reduced motion is enabled
/// (`MediaQuery.disableAnimationsOf`), the repeating controller stops and
/// [child] renders as static placeholders.
///
/// Keep opaque surfaces (cards, banners) outside [AppShimmer] so the sweep
/// stays visible on the placeholder boxes only.
class AppShimmer extends StatefulWidget {
  const AppShimmer({
    required this.child,
    this.duration = const Duration(milliseconds: 1200),
    this.baseColor,
    this.highlightColor,
    super.key,
  });

  final Widget child;
  final Duration duration;
  final Color? baseColor;
  final Color? highlightColor;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(AppShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    _syncMotion();
  }

  void _syncMotion() {
    if (AppMotion.isReducedMotion(context)) {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      return;
    }
    if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.isReducedMotion(context)) {
      return widget.child;
    }

    final colorScheme = context.colorScheme;
    final baseColor = widget.baseColor ?? colorScheme.surfaceContainerHighest;
    final highlightColor =
        widget.highlightColor ?? colorScheme.surfaceContainerLow;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: <Color>[baseColor, highlightColor, baseColor],
              stops: const <double>[0.25, 0.5, 0.75],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              transform: _SlidingGradientTransform(
                slidePercent: _controller.value,
              ),
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform({required this.slidePercent});

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(
      bounds.width * (slidePercent * 2 - 1),
      0,
      0,
    );
  }
}

/// Rounded placeholder block used inside [AppShimmer].
class AppShimmerBox extends StatelessWidget {
  const AppShimmerBox({
    required this.height,
    this.width,
    this.borderRadius = AppRadius.smallBorder,
    this.baseColor,
    this.highlightColor,
    super.key,
  });

  final double? width;
  final double height;
  final BorderRadius borderRadius;
  final Color? baseColor;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: baseColor ?? colorScheme.surfaceContainerHighest,
        borderRadius: borderRadius,
      ),
      child: SizedBox(width: width, height: height),
    );
  }
}
