import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_overflow_tooltip.dart';
import 'package:flutter_blueprint/core/widgets/inputs/app_text_form_field.dart';
import 'package:flutter_blueprint/core/widgets/inputs/quantity_stepper.dart';
import 'package:flutter_blueprint/core/widgets/layout/app_dashed_divider.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_counter.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive widget showcase card list demonstrating blueprint M3 controls.
class HomeShowcaseTab extends StatelessWidget {
  const HomeShowcaseTab({
    required this.quantity,
    required this.onQuantityChanged,
    super.key,
  });

  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppTextFormField.search(hintText: l10n.homeSearchHint),
        const SizedBox(height: AppSpacing.space200),
        Card(
          color: colorScheme.surfaceContainerLow,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.mediumBorder,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      l10n.homeCounterLabel,
                      style: context.textTheme.titleSmall,
                    ),
                    AppAnimatedCounter(
                      value: quantity * 100,
                      builder: (context, animated) => Text(
                        '${animated.round()}',
                        style: context.textTheme.titleMedium?.withColor(
                          colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space150),
                const AppDashedDivider(),
                const SizedBox(height: AppSpacing.space150),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      l10n.homeQuantityLabel,
                      style: context.textTheme.bodyMedium,
                    ),
                    QuantityStepper(
                      quantity: quantity,
                      maxQuantity: 99,
                      decrementTooltip: l10n.commonReset,
                      incrementTooltip: l10n.commonSave,
                      onDecrement: () =>
                          onQuantityChanged(quantity > 0 ? quantity - 1 : 0),
                      onIncrement: () => onQuantityChanged(quantity + 1),
                      onQuantityChanged: onQuantityChanged,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space150),
                AppOverflowTooltip(
                  child: Text(
                    l10n.homeOverflowSample,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.withColor(
                      colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space200),
        Wrap(
          spacing: AppSpacing.space100,
          runSpacing: AppSpacing.space100,
          children: <Widget>[
            AppButton.filled(
              label: l10n.commonSave,
              size: AppButtonSize.small,
              ensureMinTapTarget: true,
              onPressed: () {},
            ),
            AppButton.outlined(
              label: l10n.commonRetry,
              size: AppButtonSize.small,
              ensureMinTapTarget: true,
              onPressed: () {},
            ),
            AppButton.tonal(
              label: l10n.commonReset,
              tone: AppButtonTone.danger,
              size: AppButtonSize.small,
              ensureMinTapTarget: true,
              onPressed: () => onQuantityChanged(1),
            ),
          ],
        ),
      ],
    );
  }
}
