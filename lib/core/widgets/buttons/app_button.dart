import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/logging/observers/app_user_action_tracker.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_adaptive_text.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_press.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_switcher.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Visual surface style of [AppButton].
enum AppButtonVariant {
  /// High-emphasis solid background using the tone's primary color.
  filled,

  /// Medium-emphasis transparent button with a `1.5dp` colored border.
  outlined,

  /// Soft container-filled emphasis using M3 `*Container` / `on*Container` roles.
  tonal,

  /// Low-emphasis borderless action for inline cards and secondary links.
  text,
}

/// Semantic color intent for [AppButton].
enum AppButtonTone {
  /// Brand primary (`colorScheme.primary`) for primary workflows and confirmations.
  primary,

  /// Accent secondary (`colorScheme.secondary`) for positive / apply actions.
  secondary,

  /// Destructive (`colorScheme.error` / `colorScheme.errorContainer`) for delete, logout, and reset.
  danger,

  /// Caution amber (`extendedColors.warning`) for warning or attention-needed actions.
  warning,

  /// Neutral surface/outline styling for low-priority or utility actions.
  neutral,
}

/// Standardized `HUG` size preset for [AppButton].
enum AppButtonSize {
  /// Compact `32dp` min-height preset for pill buttons and dense toolbars.
  small,

  /// Standard `40dp` min-height preset for primary CTAs, dialogs, and forms.
  medium,
}

/// Resolved Material 3 color palette for [AppButton] across active and disabled states.
class AppButtonColors {
  const AppButtonColors({
    required this.background,
    required this.foreground,
    required this.borderColor,
    required this.borderWidth,
  });

  final Color background;
  final Color foreground;
  final Color borderColor;
  final double borderWidth;

  /// Resolves Material 3 colors from the current [BuildContext] for the given
  /// [variant], [tone], and [enabled] state.
  static AppButtonColors resolve(
    BuildContext context, {
    required AppButtonVariant variant,
    required AppButtonTone tone,
    required bool enabled,
  }) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    if (!enabled) {
      final disabledFg = colorScheme.onSurface.withValues(alpha: 0.38);
      final disabledBg = colorScheme.onSurface.withValues(alpha: 0.12);
      return switch (variant) {
        AppButtonVariant.filled || AppButtonVariant.tonal => AppButtonColors(
          background: disabledBg,
          foreground: disabledFg,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonVariant.outlined => AppButtonColors(
          background: Colors.transparent,
          foreground: disabledFg,
          borderColor: disabledBg,
          borderWidth: 1.5,
        ),
        AppButtonVariant.text => AppButtonColors(
          background: Colors.transparent,
          foreground: disabledFg,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
      };
    }

    return switch (variant) {
      AppButtonVariant.filled => switch (tone) {
        AppButtonTone.primary => AppButtonColors(
          background: colorScheme.primary,
          foreground: colorScheme.onPrimary,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.secondary => AppButtonColors(
          background: colorScheme.secondary,
          foreground: colorScheme.onSecondary,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.danger => AppButtonColors(
          background: colorScheme.error,
          foreground: colorScheme.onError,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.warning => AppButtonColors(
          background: extendedColors.warning,
          foreground: extendedColors.onWarning,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.neutral => AppButtonColors(
          background: colorScheme.surfaceContainerHighest,
          foreground: colorScheme.onSurface,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
      },
      AppButtonVariant.tonal => switch (tone) {
        AppButtonTone.primary => AppButtonColors(
          background: colorScheme.primaryContainer,
          foreground: colorScheme.onPrimaryContainer,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.secondary => AppButtonColors(
          background: colorScheme.secondaryContainer,
          foreground: colorScheme.onSecondaryContainer,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.danger => AppButtonColors(
          background: colorScheme.errorContainer,
          foreground: colorScheme.onErrorContainer,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.warning => AppButtonColors(
          background: extendedColors.warningContainer,
          foreground: extendedColors.onWarningContainer,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.neutral => AppButtonColors(
          background: colorScheme.surfaceContainerLow,
          foreground: colorScheme.onSurfaceVariant,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
      },
      AppButtonVariant.outlined => switch (tone) {
        AppButtonTone.primary => AppButtonColors(
          background: Colors.transparent,
          foreground: colorScheme.primary,
          borderColor: colorScheme.primary,
          borderWidth: 1.5,
        ),
        AppButtonTone.secondary => AppButtonColors(
          background: Colors.transparent,
          foreground: colorScheme.onSecondaryContainer,
          borderColor: colorScheme.secondary,
          borderWidth: 1.5,
        ),
        AppButtonTone.danger => AppButtonColors(
          background: Colors.transparent,
          foreground: colorScheme.error,
          borderColor: colorScheme.error,
          borderWidth: 1.5,
        ),
        AppButtonTone.warning => AppButtonColors(
          background: Colors.transparent,
          foreground: extendedColors.warning,
          borderColor: extendedColors.warning,
          borderWidth: 1.5,
        ),
        AppButtonTone.neutral => AppButtonColors(
          background: Colors.transparent,
          foreground: colorScheme.onSurface,
          borderColor: colorScheme.outline,
          borderWidth: 1.5,
        ),
      },
      AppButtonVariant.text => switch (tone) {
        AppButtonTone.primary => AppButtonColors(
          background: Colors.transparent,
          foreground: colorScheme.primary,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.secondary => AppButtonColors(
          background: Colors.transparent,
          foreground: colorScheme.onSecondaryContainer,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.danger => AppButtonColors(
          background: Colors.transparent,
          foreground: colorScheme.error,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.warning => AppButtonColors(
          background: Colors.transparent,
          foreground: extendedColors.warning,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
        AppButtonTone.neutral => AppButtonColors(
          background: Colors.transparent,
          foreground: colorScheme.onSurfaceVariant,
          borderColor: Colors.transparent,
          borderWidth: 0,
        ),
      },
    };
  }
}

/// Standardized Material 3 action button unifying `filled`, `outlined`, `tonal`,
/// and `text` variants with `HUG` sizing, tactile [AppAnimatedPress] feedback,
/// and duplicate-tap-safe `isLoading` handling.
class AppButton extends StatelessWidget {
  const AppButton.filled({
    required this.label,
    required this.onPressed,
    this.tone = AppButtonTone.primary,
    this.size = AppButtonSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.loadingLabel,
    this.expand = false,
    this.ensureMinTapTarget = false,
    this.borderRadius,
    this.contentPadding,
    this.semanticsLabel,
    super.key,
  }) : variant = AppButtonVariant.filled;

  const AppButton.outlined({
    required this.label,
    required this.onPressed,
    this.tone = AppButtonTone.primary,
    this.size = AppButtonSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.loadingLabel,
    this.expand = false,
    this.ensureMinTapTarget = false,
    this.borderRadius,
    this.contentPadding,
    this.semanticsLabel,
    super.key,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.tonal({
    required this.label,
    required this.onPressed,
    this.tone = AppButtonTone.primary,
    this.size = AppButtonSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.loadingLabel,
    this.expand = false,
    this.ensureMinTapTarget = false,
    this.borderRadius,
    this.contentPadding,
    this.semanticsLabel,
    super.key,
  }) : variant = AppButtonVariant.tonal;

  const AppButton.text({
    required this.label,
    required this.onPressed,
    this.tone = AppButtonTone.primary,
    this.size = AppButtonSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.loadingLabel,
    this.expand = false,
    this.ensureMinTapTarget = false,
    this.borderRadius,
    this.contentPadding,
    this.semanticsLabel,
    super.key,
  }) : variant = AppButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonTone tone;
  final AppButtonSize size;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final bool isLoading;
  final String? loadingLabel;
  final bool expand;
  final bool ensureMinTapTarget;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? contentPadding;
  final String? semanticsLabel;

  static const double _smallSpinnerSize = 14;
  static const double _mediumSpinnerSize = 18;
  static const double _spinnerStrokeWidth = 2;

  @override
  Widget build(BuildContext context) {
    final isVisuallyEnabled = onPressed != null || isLoading;
    final isInteractive = onPressed != null && !isLoading;
    final colors = AppButtonColors.resolve(
      context,
      variant: variant,
      tone: tone,
      enabled: isVisuallyEnabled,
    );

    final isSmall = size == AppButtonSize.small;
    final presetMinHeight = isSmall ? AppSpacing.space400 : AppSpacing.space500;
    final minHeight =
        ensureMinTapTarget && presetMinHeight < kMinInteractiveDimension
        ? kMinInteractiveDimension
        : presetMinHeight;
    final minWidth = expand
        ? double.infinity
        : (ensureMinTapTarget ? kMinInteractiveDimension : 0.0);
    final rawPadding =
        contentPadding ??
        (isSmall
            ? const EdgeInsets.symmetric(
                horizontal: AppSpacing.space150,
                vertical: AppSpacing.space75,
              )
            : const EdgeInsets.symmetric(
                horizontal: AppSpacing.space200,
                vertical: AppSpacing.space100,
              ));
    // BoxDecoration paints its border inside the container box, adding
    // 2 * borderWidth to total dimensions; subtract it from inner padding so
    // outlined and filled buttons share identical outer size.
    final resolvedEdgeInsets = rawPadding.resolve(Directionality.of(context));
    final padding = colors.borderWidth > 0
        ? EdgeInsets.fromLTRB(
            (resolvedEdgeInsets.left - colors.borderWidth).clamp(
              0.0,
              double.infinity,
            ),
            (resolvedEdgeInsets.top - colors.borderWidth).clamp(
              0.0,
              double.infinity,
            ),
            (resolvedEdgeInsets.right - colors.borderWidth).clamp(
              0.0,
              double.infinity,
            ),
            (resolvedEdgeInsets.bottom - colors.borderWidth).clamp(
              0.0,
              double.infinity,
            ),
          )
        : resolvedEdgeInsets;
    final effectiveBorderRadius = borderRadius ?? AppRadius.smallBorder;
    final gap = isSmall ? AppSpacing.space50 : AppSpacing.space100;
    final iconSize = isSmall ? AppSpacing.space200 : AppSpacing.space250;
    final spinnerSize = isSmall ? _smallSpinnerSize : _mediumSpinnerSize;
    final baseTextStyle =
        (isSmall ? context.textTheme.bodySmall : context.textTheme.titleSmall)
            ?.copyWith(color: colors.foreground);
    final fastDuration = AppMotion.resolveDuration(context, AppMotion.fast);

    final labelText = AppAdaptiveText(
      label,
      style: baseTextStyle,
      minReadableScale: 0.85,
      fallbackMaxLines: 2,
      fallbackOverflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
    );
    final hasIcons = leadingIcon != null || trailingIcon != null;
    final Widget idleContent = hasIcons
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (leadingIcon != null) ...<Widget>[
                IconTheme.merge(
                  data: IconThemeData(size: iconSize, color: colors.foreground),
                  child: leadingIcon!,
                ),
                SizedBox(width: gap),
              ],
              Flexible(child: labelText),
              if (trailingIcon != null) ...<Widget>[
                SizedBox(width: gap),
                IconTheme.merge(
                  data: IconThemeData(size: iconSize, color: colors.foreground),
                  child: trailingIcon!,
                ),
              ],
            ],
          )
        : labelText;

    final spinner = SizedBox.square(
      dimension: spinnerSize,
      child: CircularProgressIndicator(
        strokeWidth: _spinnerStrokeWidth,
        color: colors.foreground,
      ),
    );

    final Widget bodyContent;
    if (isLoading && loadingLabel != null) {
      bodyContent = AppAnimatedSwitcher(
        duration: AppMotion.fast,
        style: AppSwitcherStyle.fade,
        child: Row(
          key: const ValueKey<String>('loading-with-label'),
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            spinner,
            SizedBox(width: gap),
            Flexible(
              child: AppAdaptiveText(
                loadingLabel!,
                style: baseTextStyle,
                minReadableScale: 0.85,
                fallbackMaxLines: 2,
                fallbackOverflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    } else {
      bodyContent = Stack(
        alignment: Alignment.center,
        children: <Widget>[
          ExcludeSemantics(
            excluding: isLoading,
            child: AnimatedOpacity(
              opacity: isLoading ? 0.0 : 1.0,
              duration: fastDuration,
              curve: AppMotion.standard,
              child: idleContent,
            ),
          ),
          AppAnimatedSwitcher(
            duration: AppMotion.fast,
            style: AppSwitcherStyle.fadeScale,
            child: isLoading
                ? KeyedSubtree(
                    key: const ValueKey<String>('loading-spinner'),
                    child: spinner,
                  )
                : const SizedBox.shrink(key: ValueKey<String>('idle')),
          ),
        ],
      );
    }

    final effectiveSemanticsLabel =
        semanticsLabel ?? (isLoading ? (loadingLabel ?? label) : null);

    return AppAnimatedPress(
      enabled: isInteractive,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          enabled: isInteractive,
          label: effectiveSemanticsLabel,
          child: AnimatedContainer(
            duration: fastDuration,
            curve: AppMotion.standard,
            constraints: BoxConstraints(
              minHeight: minHeight,
              minWidth: minWidth,
            ),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: effectiveBorderRadius,
              border: colors.borderWidth > 0
                  ? Border.all(
                      color: colors.borderColor,
                      width: colors.borderWidth,
                    )
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: effectiveBorderRadius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: isInteractive
                    ? () {
                        AppUserActionTracker.trackTap(
                          semanticsLabel ?? label,
                          source: 'AppButton',
                        );
                        onPressed?.call();
                      }
                    : null,
                borderRadius: effectiveBorderRadius,
                splashColor: colors.foreground.withValues(alpha: 0.12),
                highlightColor: colors.foreground.withValues(alpha: 0.08),
                child: Padding(
                  padding: padding,
                  child: Center(
                    widthFactor: expand ? null : 1,
                    heightFactor: 1,
                    child: bodyContent,
                  ),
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
  group: 'Core Buttons',
  name: 'AppButton Gallery (Light)',
  size: Size(360, 400),
)
Widget previewAppButtonGallery() {
  return Padding(
    padding: const EdgeInsets.all(AppSpacing.space200),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppButton.filled(label: 'Continue', onPressed: () {}),
        const SizedBox(height: AppSpacing.space100),
        AppButton.filled(
          label: 'Confirm',
          tone: AppButtonTone.secondary,
          size: AppButtonSize.small,
          leadingIcon: const Icon(Icons.check_circle_outline),
          onPressed: () {},
        ),
        const SizedBox(height: AppSpacing.space100),
        AppButton.outlined(
          label: 'Share',
          tone: AppButtonTone.secondary,
          leadingIcon: const Icon(Icons.share),
          onPressed: () {},
        ),
        const SizedBox(height: AppSpacing.space100),
        AppButton.tonal(
          label: 'Reset',
          tone: AppButtonTone.danger,
          size: AppButtonSize.small,
          leadingIcon: const Icon(Icons.refresh),
          onPressed: () {},
        ),
        const SizedBox(height: AppSpacing.space100),
        AppButton.text(
          label: 'Retry',
          size: AppButtonSize.small,
          leadingIcon: const Icon(Icons.refresh),
          onPressed: () {},
        ),
        const SizedBox(height: AppSpacing.space100),
        AppButton.filled(
          label: 'Delete',
          tone: AppButtonTone.danger,
          isLoading: true,
          onPressed: () {},
        ),
      ],
    ),
  );
}
