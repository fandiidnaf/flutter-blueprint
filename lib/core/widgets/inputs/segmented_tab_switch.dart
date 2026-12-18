import 'package:flutter/semantics.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/logging/observers/app_user_action_tracker.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Option descriptor for [SegmentedTabSwitch].
class SegmentedTabOption<T> {
  const SegmentedTabOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Reusable Material 3 segmented pill switcher with accessible tab semantics.
class SegmentedTabSwitch<T> extends StatelessWidget {
  const SegmentedTabSwitch({
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    super.key,
  }) : assert(options.length >= 2, 'SegmentedTabSwitch requires >= 2 options.');

  final List<SegmentedTabOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final materialLocalizations = MaterialLocalizations.of(context);
    final duration = AppMotion.resolveDuration(context, AppMotion.medium);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: AppRadius.mediumBorder,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space100),
        child: Semantics(
          role: SemanticsRole.tabBar,
          explicitChildNodes: true,
          container: true,
          child: Row(
            children: <Widget>[
              for (var i = 0; i < options.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: AppSpacing.space150),
                Expanded(
                  child: _SegmentedTabPill(
                    label: options[i].label,
                    isSelected: options[i].value == selectedValue,
                    tabIndex: i,
                    tabCount: options.length,
                    duration: duration,
                    gradientColors: <Color>[
                      extendedColors.gradientSecondary,
                      extendedColors.gradientQuaternary,
                    ],
                    materialLocalizations: materialLocalizations,
                    onTap: () {
                      AppUserActionTracker.trackTap(
                        options[i].label,
                        source: 'SegmentedTabSwitch',
                      );
                      onChanged(options[i].value);
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentedTabPill extends StatelessWidget {
  const _SegmentedTabPill({
    required this.label,
    required this.isSelected,
    required this.tabIndex,
    required this.tabCount,
    required this.duration,
    required this.gradientColors,
    required this.materialLocalizations,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final int tabIndex;
  final int tabCount;
  final Duration duration;
  final List<Color> gradientColors;
  final MaterialLocalizations materialLocalizations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final selectedForeground = colorScheme.brightness == Brightness.dark
        ? colorScheme.onSurface
        : colorScheme.onPrimary;
    final textStyle = isSelected
        ? textTheme.labelLarge?.withColor(selectedForeground)
        : textTheme.bodyMedium?.withColor(colorScheme.onPrimaryContainer);

    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.tab,
        selected: isSelected,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Material(
            color: Colors.transparent,
            borderRadius: AppRadius.smallBorder,
            child: InkWell(
              borderRadius: AppRadius.smallBorder,
              onTap: onTap,
              child: AnimatedContainer(
                duration: duration,
                curve: AppMotion.standard,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space200,
                  vertical: AppSpacing.space100,
                ),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.smallBorder,
                  gradient: isSelected
                      ? LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: gradientColors,
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedDefaultTextStyle(
                        duration: duration,
                        curve: AppMotion.standard,
                        style: textStyle ?? DefaultTextStyle.of(context).style,
                        child: Text(
                          label,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    Semantics(
                      label: materialLocalizations.tabLabel(
                        tabIndex: tabIndex + 1,
                        tabCount: tabCount,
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
