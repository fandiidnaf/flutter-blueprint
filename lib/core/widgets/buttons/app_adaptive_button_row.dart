import 'dart:math' as math;

import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// Displays one or more [AppButton]s side by side in an equal-width [Row]
/// when every button label fits cleanly on a single line at `1.0x`, and
/// automatically stacks them vertically into a full-width [Column] whenever
/// horizontal space, long labels, or text scaling would cause wrapping.
///
/// Aligns with Material Design 3 button-row guidelines so adjacent action
/// buttons always maintain uniform height and font size.
class AppAdaptiveButtonRow extends StatelessWidget {
  const AppAdaptiveButtonRow({
    required this.buttons,
    this.horizontalSpacing = AppSpacing.space150,
    this.verticalSpacing = AppSpacing.space150,
    this.minRowWidth,
    this.stackTextScaleThreshold,
    super.key,
  });

  final List<AppButton> buttons;
  final double horizontalSpacing;
  final double verticalSpacing;
  final double? minRowWidth;
  final double? stackTextScaleThreshold;

  bool _shouldStackVertically(
    BuildContext context, {
    required double maxWidth,
  }) {
    if (!maxWidth.isFinite) return true;
    if (minRowWidth != null && maxWidth < minRowWidth!) return true;

    final textScaler = MediaQuery.textScalerOf(context);
    if (stackTextScaleThreshold != null &&
        textScaler.scale(1) > stackTextScaleThreshold!) {
      return true;
    }

    final slotWidth =
        (maxWidth - horizontalSpacing * (buttons.length - 1)) / buttons.length;
    if (slotWidth <= 0) return true;

    final textTheme = context.textTheme;
    final textDirection = Directionality.of(context);
    final defaultStyle = DefaultTextStyle.of(context).style;

    for (final button in buttons) {
      final isSmall = button.size == AppButtonSize.small;
      final padding =
          (button.contentPadding ??
                  (isSmall
                      ? const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space150,
                          vertical: AppSpacing.space75,
                        )
                      : const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space200,
                          vertical: AppSpacing.space100,
                        )))
              .resolve(textDirection);

      final borderWidth = button.variant == AppButtonVariant.outlined
          ? 3.0
          : 0.0;
      final gap = isSmall ? AppSpacing.space50 : AppSpacing.space100;
      final defaultIconSize = isSmall
          ? AppSpacing.space200
          : AppSpacing.space250;
      final reservedIconSize = math.max(defaultIconSize, AppSpacing.space300);

      var reservedWidth = padding.horizontal + borderWidth;
      if (button.leadingIcon != null) {
        reservedWidth += reservedIconSize + gap;
      }
      if (button.trailingIcon != null) {
        reservedWidth += reservedIconSize + gap;
      }

      final availableTextWidth = slotWidth - reservedWidth;
      if (availableTextWidth <= 0) return true;

      final activeText = button.isLoading && button.loadingLabel != null
          ? button.loadingLabel!
          : button.label;
      final labelStyle = defaultStyle.merge(
        isSmall ? textTheme.bodySmall : textTheme.titleSmall,
      );

      final painter = TextPainter(
        text: TextSpan(text: activeText, style: labelStyle),
        maxLines: 1,
        textDirection: textDirection,
        textScaler: textScaler,
      )..layout();
      final textWidth = painter.width;
      painter.dispose();

      if (textWidth > availableTextWidth) return true;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (buttons.isEmpty) {
      return const SizedBox.shrink();
    }

    if (buttons.length == 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[buttons.first],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (_shouldStackVertically(context, maxWidth: constraints.maxWidth)) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (var i = 0; i < buttons.length; i++) ...<Widget>[
                if (i > 0) SizedBox(height: verticalSpacing),
                buttons[i],
              ],
            ],
          );
        }

        return Row(
          children: <Widget>[
            for (var i = 0; i < buttons.length; i++) ...<Widget>[
              if (i > 0) SizedBox(width: horizontalSpacing),
              Expanded(child: buttons[i]),
            ],
          ],
        );
      },
    );
  }
}
