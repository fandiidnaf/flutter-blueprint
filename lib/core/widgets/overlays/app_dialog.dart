import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_adaptive_button_row.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic tone for [AppDialog] accents and confirmation actions.
enum AppDialogTone {
  /// Brand primary confirmation (`colorScheme.primary`).
  primary,

  /// Accent confirmation (`colorScheme.secondary`).
  secondary,

  /// Caution amber confirmation (`extendedColors.warning`).
  warning,

  /// Destructive confirmation (`colorScheme.error`).
  danger,
}

/// Opens a standardized Material 3 dialog using [AppMotion.medium] fade+scale
/// transitions and optional [routeName] for `AppRouteObserver` tracking.
///
/// Always prefer [showAppDialog], [showAppConfirmDialog], or [showAppInfoDialog]
/// over calling `showDialog` / `showGeneralDialog` directly.
Future<T?> showAppDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? routeName,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  Color? barrierColor,
}) {
  final duration = AppMotion.resolveDuration(context, AppMotion.medium);

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: barrierColor ?? context.colorScheme.scrim,
    transitionDuration: duration,
    useRootNavigator: useRootNavigator,
    routeSettings: routeName == null ? null : RouteSettings(name: routeName),
    pageBuilder: (dialogContext, _, _) => builder(dialogContext),
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.emphasizedDecelerate,
        reverseCurve: AppMotion.emphasizedAccelerate,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Shows a standardized two-button confirmation [AppDialog] and resolves to
/// `true` when confirmed or `false` when cancelled/dismissed.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  AppDialogTone tone = AppDialogTone.primary,
  IconData? icon,
  bool barrierDismissible = true,
  String? routeName,
}) async {
  final result = await showAppDialog<bool>(
    context,
    routeName: routeName,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) => AppDialog.confirm(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel:
          cancelLabel ??
          MaterialLocalizations.of(dialogContext).cancelButtonLabel,
      tone: tone,
      icon: icon,
      onCancel: () => Navigator.of(dialogContext).pop(false),
      onConfirm: () => Navigator.of(dialogContext).pop(true),
    ),
  );
  return result ?? false;
}

/// Shows a standardized single-action informational [AppDialog].
Future<void> showAppInfoDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  AppDialogTone tone = AppDialogTone.primary,
  IconData? icon,
  bool barrierDismissible = true,
  String? routeName,
}) {
  return showAppDialog<void>(
    context,
    routeName: routeName,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) => AppDialog.info(
      title: title,
      message: message,
      confirmLabel: confirmLabel ?? dialogContext.l10n.commonClose,
      tone: tone,
      icon: icon,
      onConfirm: () => Navigator.of(dialogContext).pop(),
    ),
  );
}

enum _AppDialogKind { confirm, info, custom }

/// Standardized Material 3 dialog with `16dp` rounded surfaces, clean dividers,
/// scroll-safe bodies, and [AppAdaptiveButtonRow] footer actions.
class AppDialog extends StatelessWidget {
  const AppDialog.confirm({
    required String this.title,
    required String this.message,
    required String this.confirmLabel,
    required String this.cancelLabel,
    required VoidCallback this.onConfirm,
    this.onCancel,
    this.tone = AppDialogTone.primary,
    this.icon,
    this.maxWidth = _defaultMaxWidth,
    super.key,
  }) : _kind = _AppDialogKind.confirm,
       media = null,
       headerTrailing = null,
       showHeaderDivider = false,
       body = null,
       actions = const <AppButton>[],
       contentPadding = const EdgeInsets.all(AppSpacing.space250);

  const AppDialog.info({
    required String this.title,
    required String this.message,
    required String this.confirmLabel,
    required VoidCallback this.onConfirm,
    this.tone = AppDialogTone.primary,
    this.icon,
    this.maxWidth = _defaultMaxWidth,
    super.key,
  }) : _kind = _AppDialogKind.info,
       cancelLabel = null,
       onCancel = null,
       media = null,
       headerTrailing = null,
       showHeaderDivider = false,
       body = null,
       actions = const <AppButton>[],
       contentPadding = const EdgeInsets.all(AppSpacing.space250);

  const AppDialog.custom({
    required Widget this.body,
    this.title,
    this.media,
    this.headerTrailing,
    this.showHeaderDivider = true,
    this.actions = const <AppButton>[],
    this.tone = AppDialogTone.primary,
    this.maxWidth = _defaultMaxWidth,
    this.contentPadding = const EdgeInsets.all(AppSpacing.space250),
    super.key,
  }) : _kind = _AppDialogKind.custom,
       message = null,
       confirmLabel = null,
       cancelLabel = null,
       onConfirm = null,
       onCancel = null,
       icon = null;

  static const double _defaultMaxWidth = 420;

  final _AppDialogKind _kind;
  final String? title;
  final String? message;
  final String? confirmLabel;
  final String? cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final AppDialogTone tone;
  final IconData? icon;
  final Widget? media;
  final Widget? headerTrailing;
  final bool showHeaderDivider;
  final Widget? body;
  final List<AppButton> actions;
  final double maxWidth;
  final EdgeInsetsGeometry contentPadding;

  AppButtonTone _resolveButtonTone() {
    return switch (tone) {
      AppDialogTone.primary => AppButtonTone.primary,
      AppDialogTone.secondary => AppButtonTone.secondary,
      AppDialogTone.warning => AppButtonTone.warning,
      AppDialogTone.danger => AppButtonTone.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final resolvedPadding = contentPadding.resolve(Directionality.of(context));

    if (_kind == _AppDialogKind.custom) {
      return Dialog(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(AppSpacing.space300),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.largeBorder,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ?media,
              if (title != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    resolvedPadding.left,
                    resolvedPadding.top,
                    resolvedPadding.right,
                    AppSpacing.space150,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                title!,
                                style: context.textTheme.titleMedium?.withColor(
                                  extendedColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          ?headerTrailing,
                        ],
                      ),
                      if (showHeaderDivider) ...<Widget>[
                        const SizedBox(height: AppSpacing.space100),
                        Divider(
                          color: colorScheme.outline,
                          height: 1,
                          thickness: 1,
                        ),
                      ],
                    ],
                  ),
                ),
              Flexible(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.fromLTRB(
                      resolvedPadding.left,
                      title == null ? resolvedPadding.top : AppSpacing.space50,
                      resolvedPadding.right,
                      actions.isEmpty
                          ? resolvedPadding.bottom
                          : AppSpacing.space200,
                    ),
                    children: <Widget>[body!],
                  ),
                ),
              ),
              if (actions.isNotEmpty)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    resolvedPadding.left,
                    AppSpacing.space0,
                    resolvedPadding.right,
                    resolvedPadding.bottom,
                  ),
                  child: AppAdaptiveButtonRow(buttons: actions),
                ),
            ],
          ),
        ),
      );
    }

    final resolvedButtons = _kind == _AppDialogKind.confirm
        ? <AppButton>[
            AppButton.outlined(
              label: cancelLabel!,
              tone: AppButtonTone.primary,
              ensureMinTapTarget: true,
              onPressed: onCancel ?? () => Navigator.of(context).pop(false),
            ),
            AppButton.filled(
              label: confirmLabel!,
              tone: _resolveButtonTone(),
              ensureMinTapTarget: true,
              onPressed: onConfirm,
            ),
          ]
        : <AppButton>[
            AppButton.filled(
              label: confirmLabel!,
              tone: _resolveButtonTone(),
              ensureMinTapTarget: true,
              onPressed: onConfirm,
            ),
          ];

    return Dialog(
      backgroundColor: colorScheme.surface,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.all(AppSpacing.space300),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.largeBorder),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: resolvedPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Align(
                  alignment: Alignment.centerLeft,
                  child: _DialogToneIconBadge(icon: icon!, tone: tone),
                ),
                const SizedBox(height: AppSpacing.space150),
              ],
              Semantics(
                header: true,
                child: Text(
                  title!,
                  style: context.textTheme.titleMedium?.withColor(
                    extendedColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space100),
              Flexible(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: <Widget>[
                      Text(
                        message!,
                        style: context.textTheme.bodyMedium?.withColor(
                          extendedColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space250),
              AppAdaptiveButtonRow(buttons: resolvedButtons),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogToneIconBadge extends StatelessWidget {
  const _DialogToneIconBadge({required this.icon, required this.tone});

  final IconData icon;
  final AppDialogTone tone;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    final (Color bg, Color fg) = switch (tone) {
      AppDialogTone.primary => (
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
      ),
      AppDialogTone.secondary => (
        colorScheme.secondaryContainer,
        colorScheme.onSecondaryContainer,
      ),
      AppDialogTone.warning => (
        extendedColors.warningContainer,
        extendedColors.onWarningContainer,
      ),
      AppDialogTone.danger => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
      ),
    };

    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.fullBorder,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space125),
          child: Icon(icon, color: fg, size: AppSpacing.space300),
        ),
      ),
    );
  }
}

@AppPreview(
  group: 'Core Overlays',
  name: 'AppDialog Confirm Danger (Light)',
  size: Size(412, 280),
)
Widget previewAppDialogConfirm() {
  return Center(
    child: AppDialog.confirm(
      title: 'Sign out?',
      message: 'You will be signed out of this session and can sign in again.',
      cancelLabel: 'Cancel',
      confirmLabel: 'Sign out',
      tone: AppDialogTone.danger,
      icon: Icons.logout,
      onCancel: () {},
      onConfirm: () {},
    ),
  );
}
