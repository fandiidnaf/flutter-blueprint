import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic tone variants for [AppSnackBar].
enum AppSnackBarTone {
  /// Neutral / informational status (`colorScheme.inverseSurface`).
  info,

  /// Positive / saved confirmation (`extendedColors.successContainer`).
  success,

  /// Caution / validation hint (`extendedColors.warningContainer`).
  warning,

  /// Failure / error notification (`colorScheme.errorContainer`).
  error,
}

/// Centralized Material 3 floating snackbar helper ensuring consistent styling,
/// semantic tone colors, queue replacement (`hideCurrentSnackBar`), and live
/// screen-reader announcements across the entire app.
///
/// Always prefer [AppSnackBar.show] or [AppSnackBar.showFailure] over calling
/// `ScaffoldMessenger.of(context).showSnackBar(...)` directly.
abstract final class AppSnackBar {
  static const Duration _defaultDuration = Duration(seconds: 4);
  static const Duration _actionDuration = Duration(seconds: 6);

  /// Shows a floating Material 3 [SnackBar] with [tone] styling.
  static void show(
    BuildContext context, {
    required String message,
    AppSnackBarTone tone = AppSnackBarTone.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    IconData? icon,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final resolved = _resolveStyle(context, tone: tone, iconOverride: icon);
    final hasAction = actionLabel != null && onAction != null;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: resolved.backgroundColor,
          elevation: 2,
          duration:
              duration ?? (hasAction ? _actionDuration : _defaultDuration),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.mediumBorder,
            side: resolved.borderColor == null
                ? BorderSide.none
                : BorderSide(
                    color: resolved.borderColor!.withValues(alpha: 0.45),
                  ),
          ),
          content: AppSnackBarContent(
            message: message,
            icon: resolved.icon,
            foregroundColor: resolved.foregroundColor,
          ),
          action: hasAction
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: resolved.actionColor,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }

  /// Shows a localized error [SnackBar] for [failure] with an optional retry
  /// action.
  static void showFailure(
    BuildContext context,
    AppFailure failure, {
    VoidCallback? onRetry,
    String? retryLabel,
    Duration? duration,
  }) {
    final l10n = context.l10n;
    final baseMessage = failure.toLocalizedMessage(l10n);
    final displayCode = failure.displayCode;
    final message = displayCode == null
        ? baseMessage
        : '$baseMessage (${l10n.errorCodeLabel(code: displayCode)})';

    show(
      context,
      message: message,
      tone: AppSnackBarTone.error,
      actionLabel: onRetry == null ? null : (retryLabel ?? l10n.commonRetry),
      onAction: onRetry,
      duration: duration,
    );
  }

  static _AppSnackBarStyle _resolveStyle(
    BuildContext context, {
    required AppSnackBarTone tone,
    IconData? iconOverride,
  }) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    return switch (tone) {
      AppSnackBarTone.info => _AppSnackBarStyle(
        backgroundColor: colorScheme.inverseSurface,
        foregroundColor: colorScheme.onInverseSurface,
        actionColor: colorScheme.inversePrimary,
        icon: iconOverride ?? Icons.info_outline,
      ),
      AppSnackBarTone.success => _AppSnackBarStyle(
        backgroundColor: extendedColors.successContainer,
        foregroundColor: extendedColors.onSuccessContainer,
        actionColor: extendedColors.onSuccessContainer,
        borderColor: extendedColors.success,
        icon: iconOverride ?? Icons.check_circle_outline,
      ),
      AppSnackBarTone.warning => _AppSnackBarStyle(
        backgroundColor: extendedColors.warningContainer,
        foregroundColor: extendedColors.onWarningContainer,
        actionColor: extendedColors.onWarningContainer,
        borderColor: extendedColors.warning,
        icon: iconOverride ?? Icons.warning_amber_rounded,
      ),
      AppSnackBarTone.error => _AppSnackBarStyle(
        backgroundColor: colorScheme.errorContainer,
        foregroundColor: colorScheme.onErrorContainer,
        actionColor: colorScheme.onErrorContainer,
        borderColor: colorScheme.error,
        icon: iconOverride ?? Icons.error_outline,
      ),
    };
  }
}

/// Visual content rendered inside [AppSnackBar] with live-region semantics.
class AppSnackBarContent extends StatelessWidget {
  const AppSnackBarContent({
    required this.message,
    required this.icon,
    required this.foregroundColor,
    super.key,
  });

  final String message;
  final IconData icon;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        children: <Widget>[
          ExcludeSemantics(
            child: Icon(
              icon,
              color: foregroundColor,
              size: AppSpacing.space250,
            ),
          ),
          const SizedBox(width: AppSpacing.space150),
          Expanded(
            child: Text(
              message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyMedium?.withColor(foregroundColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppSnackBarStyle {
  const _AppSnackBarStyle({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.actionColor,
    required this.icon,
    this.borderColor,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final Color actionColor;
  final Color? borderColor;
  final IconData icon;
}

@AppPreview(
  group: 'Core Feedback',
  name: 'AppSnackBar Tones (Light)',
  size: Size(380, 260),
)
Widget previewAppSnackBarGallery() {
  return Builder(
    builder: (context) {
      final tones = AppSnackBarTone.values;
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.space200),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (var i = 0; i < tones.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: AppSpacing.space100),
              Builder(
                builder: (ctx) {
                  final style = AppSnackBar._resolveStyle(
                    ctx,
                    tone: tones[i],
                  );
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: style.backgroundColor,
                      borderRadius: AppRadius.mediumBorder,
                      border: style.borderColor == null
                          ? null
                          : Border.all(
                              color: style.borderColor!.withValues(alpha: 0.45),
                            ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space200,
                        vertical: AppSpacing.space150,
                      ),
                      child: AppSnackBarContent(
                        message: 'Sample ${tones[i].name} notification',
                        icon: style.icon,
                        foregroundColor: style.foregroundColor,
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      );
    },
  );
}
