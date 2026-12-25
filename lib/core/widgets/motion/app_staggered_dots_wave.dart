import 'dart:math' as math;

import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Pure-Flutter staggered wave loading indicator (5 pill bars gliding and
/// stretching smoothly like `staggeredDotsWave`) with zero extra dependencies.
///
/// Automatically pauses on a balanced static wave when
/// [AppMotion.isReducedMotion] is enabled.
class AppStaggeredDotsWave extends StatefulWidget {
  const AppStaggeredDotsWave({
    this.size = 44,
    this.color,
    this.barCount = 5,
    this.duration = const Duration(milliseconds: 1100),
    super.key,
  });

  final double size;
  final Color? color;
  final int barCount;
  final Duration duration;

  @override
  State<AppStaggeredDotsWave> createState() => _AppStaggeredDotsWaveState();
}

class _AppStaggeredDotsWaveState extends State<AppStaggeredDotsWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  bool _reducedMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = AppMotion.isReducedMotion(context);
    if (_reducedMotion == reduced && (_controller.isAnimating || reduced)) {
      return;
    }
    _reducedMotion = reduced;
    if (reduced) {
      _controller
        ..stop()
        ..value = 0.0;
    } else if (!_controller.isAnimating) {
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
    final resolvedColor = widget.color ?? context.colorScheme.primary;
    final barCount = widget.barCount < 3 ? 3 : widget.barCount;

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _StaggeredDotsWavePainter(
                  progress: _controller.value,
                  color: resolvedColor,
                  barCount: barCount,
                  isStatic: _reducedMotion,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StaggeredDotsWavePainter extends CustomPainter {
  const _StaggeredDotsWavePainter({
    required this.progress,
    required this.color,
    required this.barCount,
    required this.isStatic,
  });

  final double progress;
  final Color color;
  final int barCount;
  final bool isStatic;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final slotWidth = size.width / (barCount * 2 - 1);
    final barWidth = slotWidth;
    final minHeight = barWidth * 1.15;
    final maxHeight = size.height * 0.88;
    final centerY = size.height / 2;
    final radius = Radius.circular(barWidth / 2);

    for (var i = 0; i < barCount; i++) {
      final double wave;
      if (isStatic) {
        final normalizedIndex = (i / (barCount - 1)) * 2 - 1;
        wave = 1 - normalizedIndex.abs() * 0.65;
      } else {
        final phase = (progress * 2 * math.pi) - (i * 0.62);
        wave = (math.sin(phase) + 1) / 2;
      }

      final barHeight = minHeight + (maxHeight - minHeight) * wave;
      final driftY = isStatic ? 0.0 : (0.5 - wave) * (size.height * 0.06);
      final left = i * (barWidth + slotWidth);
      final top = centerY - (barHeight / 2) + driftY;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, barWidth, barHeight),
          radius,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StaggeredDotsWavePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.barCount != barCount ||
        oldDelegate.isStatic != isStatic;
  }
}

@AppPreview(
  group: 'Core Motion',
  name: 'AppStaggeredDotsWave (Light)',
  size: Size(120, 120),
)
Widget previewAppStaggeredDotsWave() {
  return const Center(child: AppStaggeredDotsWave());
}
