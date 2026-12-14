import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal dashed line divider using [AppSpacing] tokens and [ColorScheme.outline]
/// by default.
class AppDashedDivider extends StatelessWidget {
  const AppDashedDivider({
    this.color,
    this.dashWidth = AppSpacing.space100,
    this.dashSpace = AppSpacing.space100,
    this.strokeWidth = 1,
    super.key,
  });

  final Color? color;
  final double dashWidth;
  final double dashSpace;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? context.colorScheme.outline;

    return ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: AppSpacing.space25,
        child: CustomPaint(
          painter: _DashedLinePainter(
            color: resolvedColor,
            dashWidth: dashWidth,
            dashSpace: dashSpace,
            strokeWidth: strokeWidth,
          ),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({
    required this.color,
    required this.dashWidth,
    required this.dashSpace,
    required this.strokeWidth,
  });

  final Color color;
  final double dashWidth;
  final double dashSpace;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    var startX = 0.0;
    final centerY = size.height / 2;

    while (startX < size.width) {
      final endX = (startX + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(Offset(startX, centerY), Offset(endX, centerY), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dashWidth != dashWidth ||
      oldDelegate.dashSpace != dashSpace ||
      oldDelegate.strokeWidth != strokeWidth;
}
