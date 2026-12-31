import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Refined, animated Material 3 checkbox tile replacing raw `CheckboxListTile`
/// with a custom rounded-square indicator, subtle tinted active container,
/// reduced-motion-aware transitions, and a `>= 48dp` interactive target.
class AppCheckboxTile extends StatelessWidget {
  const AppCheckboxTile({
    required this.value,
    required this.onChanged,
    required this.label,
    this.subtitle,
    this.enabled = true,
    super.key,
  });

  /// Current checked state.
  final bool value;

  /// Invoked with the toggled boolean value when the tile is tapped.
  final ValueChanged<bool>? onChanged;

  /// Primary label rendered beside the custom checkbox indicator.
  final String label;

  /// Optional secondary helper text rendered beneath [label].
  final String? subtitle;

  /// Whether the control accepts interaction.
  final bool enabled;

  static const double _boxSize = 22;
  static const double _iconSize = 15;
  static const double _borderWidth = 1.5;

  bool get _isInteractive => enabled && onChanged != null;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final duration = AppMotion.resolveDuration(context, AppMotion.fast);

    final containerColor = value
        ? colorScheme.primaryContainer.withValues(alpha: 0.36)
        : colorScheme.surfaceContainerLowest;
    final containerBorderColor = value
        ? colorScheme.primary.withValues(alpha: 0.45)
        : colorScheme.outlineVariant;

    final boxFillColor = value
        ? (enabled ? colorScheme.primary : extendedColors.textMuted)
        : Colors.transparent;
    final boxBorderColor = value
        ? boxFillColor
        : (enabled ? colorScheme.outline : extendedColors.textMuted);

    final labelColor = enabled
        ? extendedColors.textPrimary
        : extendedColors.textMuted;
    final subtitleColor = enabled
        ? extendedColors.textSecondary
        : extendedColors.textMuted;

    final indicator = AnimatedContainer(
      duration: duration,
      curve: AppMotion.standard,
      width: _boxSize,
      height: _boxSize,
      decoration: BoxDecoration(
        color: boxFillColor,
        borderRadius: BorderRadius.circular(AppRadius.extraSmall + 2),
        border: Border.all(color: boxBorderColor, width: _borderWidth),
      ),
      child: Center(
        child: AnimatedScale(
          duration: duration,
          curve: AppMotion.emphasizedDecelerate,
          scale: value ? 1 : 0.4,
          child: AnimatedOpacity(
            duration: duration,
            curve: AppMotion.standard,
            opacity: value ? 1 : 0,
            child: Icon(
              Icons.check_rounded,
              size: _iconSize,
              color: colorScheme.onPrimary,
            ),
          ),
        ),
      ),
    );

    return Semantics(
      checked: value,
      enabled: _isInteractive,
      button: true,
      label: subtitle == null ? label : '$label, $subtitle',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.standard,
        decoration: BoxDecoration(
          color: containerColor,
          borderRadius: AppRadius.smallBorder,
          border: Border.all(color: containerBorderColor),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: AppRadius.smallBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _isInteractive ? () => onChanged!(!value) : null,
            borderRadius: AppRadius.smallBorder,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space150,
                  vertical: AppSpacing.space100,
                ),
                child: Row(
                  crossAxisAlignment: subtitle == null
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.only(top: subtitle == null ? 0 : 2),
                      child: indicator,
                    ),
                    const SizedBox(width: AppSpacing.space150),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            label,
                            style: context.textTheme.bodyMedium
                                ?.withWeight(
                                  value ? FontWeight.w600 : FontWeight.w500,
                                )
                                .withColor(labelColor),
                          ),
                          if (subtitle != null &&
                              subtitle!.trim().isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppSpacing.space25),
                            Text(
                              subtitle!,
                              style: context.textTheme.bodySmall?.withColor(
                                subtitleColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@AppPreview(
  group: 'Core Inputs',
  name: 'AppCheckboxTile (Light)',
  size: Size(360, 180),
)
Widget previewAppCheckboxTile() {
  return Padding(
    padding: const EdgeInsets.all(AppSpacing.space200),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AppCheckboxTile(
          value: false,
          onChanged: (_) {},
          label: 'Save to quick access',
        ),
        const SizedBox(height: AppSpacing.space150),
        AppCheckboxTile(
          value: true,
          onChanged: (_) {},
          label: 'Save to quick access',
          subtitle: 'Appears automatically in your saved list',
        ),
      ],
    ),
  );
}
