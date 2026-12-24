import 'package:flutter/scheduler.dart';
import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_breakpoints.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

/// Semantic tone variants for [AppToast].
enum AppToastTone {
  /// Neutral / informational status (`colorScheme.inverseSurface`).
  info,

  /// Positive / saved confirmation (`extendedColors.successContainer`).
  success,

  /// Caution / validation hint (`extendedColors.warningContainer`).
  warning,

  /// Failure / error notification (`colorScheme.errorContainer`).
  error,
}

/// Centralized Material 3 toast helper backed by `toastification` (`^3.2.2`).
///
/// Renders every transient and persistent status notification consistently at
/// [Alignment.topCenter] with `maxToastLimit: 1`, M3 surface/border tokens,
/// live-region semantics, optional action/retry buttons, close button, and
/// upward swipe-to-dismiss.
///
/// Always use [AppToast.show], [AppToast.showPersistent], or
/// [AppToast.showFailure] instead of Flutter's raw `SnackBar` or importing
/// `package:toastification/toastification.dart` directly.
abstract final class AppToast {
  static const Duration _defaultDuration = Duration(seconds: 4);
  static const Duration _actionDuration = Duration(seconds: 6);
  static const double _dismissDragThreshold = 28;
  static const double _dismissVelocityThreshold = -250;

  /// Shared global configuration passed to `ToastificationWrapper` in
  /// `BlueprintApp` and test harnesses.
  static final ToastificationConfig defaultConfig = ToastificationConfig(
    alignment: Alignment.topCenter,
    itemWidth: AppBreakpoints.readableMaxWidth,
    maxToastLimit: 1,
    animationDuration: AppMotion.medium,
    applyMediaQueryViewInsets: true,
    marginBuilder: _buildMargin,
  );

  static EdgeInsetsGeometry _buildMargin(
    BuildContext context,
    AlignmentGeometry alignment,
  ) {
    final y = alignment.resolve(Directionality.of(context)).y;
    if (y <= -0.5) {
      return const EdgeInsets.fromLTRB(
        AppSpacing.space200,
        AppSpacing.space100,
        AppSpacing.space200,
        AppSpacing.space0,
      );
    }
    if (y >= 0.5) {
      return const EdgeInsets.fromLTRB(
        AppSpacing.space200,
        AppSpacing.space0,
        AppSpacing.space200,
        AppSpacing.space100,
      );
    }
    return const EdgeInsets.symmetric(horizontal: AppSpacing.space200);
  }

  /// Shows a top-floating Material 3 toast with [tone] styling.
  static ToastificationItem? show(
    BuildContext context, {
    required String message,
    AppToastTone tone = AppToastTone.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    IconData? icon,
    bool showCloseButton = false,
    bool autoClose = true,
    VoidCallback? onUserDismissed,
  }) {
    if (!context.mounted) return null;

    final hasAction = actionLabel != null && onAction != null;
    final effectiveDuration = !autoClose
        ? null
        : (duration ?? (hasAction ? _actionDuration : _defaultDuration));
    final animDuration = AppMotion.resolveDuration(context, AppMotion.medium);

    final item = toastification.showCustom(
      context: context,
      alignment: Alignment.topCenter,
      animationDuration: animDuration,
      autoCloseDuration: effectiveDuration,
      animationBuilder: _buildTransition,
      builder: (toastContext, item) => AppToastCard(
        item: item,
        message: message,
        tone: tone,
        iconOverride: icon,
        actionLabel: actionLabel,
        onAction: onAction,
        showCloseButton: showCloseButton,
        onUserDismissed: onUserDismissed,
      ),
    );
    // toastification 3.2.2 schedules _addItemToList via addPostFrameCallback
    // without calling ensureVisualUpdate when its OverlayEntry already exists.
    SchedulerBinding.instance.ensureVisualUpdate();
    return item;
  }

  /// Shows a persistent top-floating toast that stays visible until dismissed
  /// via the close button, upward swipe, or [dismiss].
  static ToastificationItem? showPersistent(
    BuildContext context, {
    required String message,
    AppToastTone tone = AppToastTone.warning,
    IconData? icon,
    String? actionLabel,
    VoidCallback? onAction,
    VoidCallback? onUserDismissed,
  }) {
    return show(
      context,
      message: message,
      tone: tone,
      icon: icon,
      actionLabel: actionLabel,
      onAction: onAction,
      showCloseButton: true,
      autoClose: false,
      onUserDismissed: onUserDismissed,
    );
  }

  /// Shows a localized error toast for [failure] with semantic tone/icon
  /// differentiated by [AppFailureType] and an optional retry action.
  static ToastificationItem? showFailure(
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

    final (tone, icon) = switch (failure.type) {
      AppFailureType.network => (AppToastTone.warning, Icons.wifi_off_rounded),
      AppFailureType.timeout ||
      AppFailureType.connectionTimeout ||
      AppFailureType.sendTimeout ||
      AppFailureType.receiveTimeout => (
        AppToastTone.warning,
        Icons.schedule_rounded,
      ),
      AppFailureType.badCertificate => (
        AppToastTone.error,
        Icons.gpp_bad_outlined,
      ),
      AppFailureType.unauthorized || AppFailureType.forbidden => (
        AppToastTone.error,
        Icons.lock_outline_rounded,
      ),
      AppFailureType.cancelled => (AppToastTone.info, Icons.info_outline),
      AppFailureType.notFound ||
      AppFailureType.validation ||
      AppFailureType.server ||
      AppFailureType.parse ||
      AppFailureType.unexpected => (AppToastTone.error, Icons.error_outline),
    };

    return show(
      context,
      message: message,
      tone: tone,
      icon: icon,
      actionLabel: onRetry == null ? null : (retryLabel ?? l10n.commonRetry),
      onAction: onRetry,
      duration: duration,
    );
  }

  /// Dismisses a specific [item] returned by [show] or [showPersistent].
  static void dismiss(
    ToastificationItem? item, {
    bool showRemoveAnimation = true,
  }) {
    if (item == null) return;
    toastification.dismiss(item, showRemoveAnimation: showRemoveAnimation);
  }

  /// Dismisses all active toasts managed by `toastification`.
  static void dismissAll({bool delayForAnimation = true}) {
    toastification.dismissAll(delayForAnimation: delayForAnimation);
  }

  static Widget _buildTransition(
    BuildContext context,
    Animation<double> animation,
    Alignment alignment,
    Widget child,
  ) {
    final reducedMotion = AppMotion.isReducedMotion(context);
    final curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.emphasizedDecelerate,
      reverseCurve: AppMotion.emphasizedAccelerate,
    );
    if (reducedMotion) {
      return FadeTransition(opacity: curved, child: child);
    }
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -0.35),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }

  static _AppToastStyle _resolveStyle(
    BuildContext context, {
    required AppToastTone tone,
    IconData? iconOverride,
  }) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    return switch (tone) {
      AppToastTone.info => _AppToastStyle(
        backgroundColor: colorScheme.inverseSurface,
        foregroundColor: colorScheme.onInverseSurface,
        actionColor: colorScheme.inversePrimary,
        icon: iconOverride ?? Icons.info_outline,
      ),
      AppToastTone.success => _AppToastStyle(
        backgroundColor: extendedColors.successContainer,
        foregroundColor: extendedColors.onSuccessContainer,
        actionColor: extendedColors.onSuccessContainer,
        borderColor: extendedColors.success,
        icon: iconOverride ?? Icons.check_circle_outline,
      ),
      AppToastTone.warning => _AppToastStyle(
        backgroundColor: extendedColors.warningContainer,
        foregroundColor: extendedColors.onWarningContainer,
        actionColor: extendedColors.onWarningContainer,
        borderColor: extendedColors.warning,
        icon: iconOverride ?? Icons.warning_amber_rounded,
      ),
      AppToastTone.error => _AppToastStyle(
        backgroundColor: colorScheme.errorContainer,
        foregroundColor: colorScheme.onErrorContainer,
        actionColor: colorScheme.onErrorContainer,
        borderColor: colorScheme.error,
        icon: iconOverride ?? Icons.error_outline,
      ),
    };
  }
}

/// Visual Material 3 floating card rendered inside `toastification` overlays.
class AppToastCard extends StatefulWidget {
  const AppToastCard({
    required this.message,
    required this.tone,
    this.item,
    this.iconOverride,
    this.actionLabel,
    this.onAction,
    this.showCloseButton = false,
    this.onUserDismissed,
    super.key,
  });

  final ToastificationItem? item;
  final String message;
  final AppToastTone tone;
  final IconData? iconOverride;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showCloseButton;
  final VoidCallback? onUserDismissed;

  @override
  State<AppToastCard> createState() => _AppToastCardState();
}

class _AppToastCardState extends State<AppToastCard> {
  double _dragOffsetY = 0;

  void _handleUserDismiss() {
    AppToast.dismiss(widget.item);
    widget.onUserDismissed?.call();
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    final nextOffset = (_dragOffsetY + details.delta.dy).clamp(
      -AppSpacing.space900,
      0.0,
    );
    if (nextOffset != _dragOffsetY) {
      setState(() => _dragOffsetY = nextOffset);
    }
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (_dragOffsetY <= -AppToast._dismissDragThreshold ||
        velocity <= AppToast._dismissVelocityThreshold) {
      _handleUserDismiss();
      return;
    }
    if (_dragOffsetY != 0) {
      setState(() => _dragOffsetY = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = AppToast._resolveStyle(
      context,
      tone: widget.tone,
      iconOverride: widget.iconOverride,
    );
    final hasAction = widget.actionLabel != null && widget.onAction != null;
    final hasTrailingControl = hasAction || widget.showCloseButton;

    final card = Material(
      color: style.backgroundColor,
      elevation: 2,
      shadowColor: context.colorScheme.shadow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mediumBorder,
        side: style.borderColor == null
            ? BorderSide.none
            : BorderSide(color: style.borderColor!.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.space200,
          right: hasTrailingControl ? AppSpacing.space50 : AppSpacing.space200,
          top: hasTrailingControl ? AppSpacing.space50 : AppSpacing.space150,
          bottom: hasTrailingControl ? AppSpacing.space50 : AppSpacing.space150,
        ),
        child: Row(
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(
                style.icon,
                color: style.foregroundColor,
                size: AppSpacing.space250,
              ),
            ),
            const SizedBox(width: AppSpacing.space150),
            Expanded(
              child: Semantics(
                liveRegion: true,
                container: true,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: hasTrailingControl
                        ? AppSpacing.space100
                        : AppSpacing.space0,
                  ),
                  child: Text(
                    widget.message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.withColor(
                      style.foregroundColor,
                    ),
                  ),
                ),
              ),
            ),
            if (hasAction) ...<Widget>[
              const SizedBox(width: AppSpacing.space50),
              TextButton(
                onPressed: () {
                  AppToast.dismiss(widget.item);
                  widget.onAction?.call();
                },
                style: TextButton.styleFrom(
                  foregroundColor: style.actionColor,
                  minimumSize: const Size(
                    AppSpacing.space600,
                    AppSpacing.space600,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space150,
                  ),
                ),
                child: Text(
                  widget.actionLabel!,
                  style: context.textTheme.labelLarge?.withColor(
                    style.actionColor,
                  ),
                ),
              ),
            ],
            if (widget.showCloseButton) ...<Widget>[
              const SizedBox(width: AppSpacing.space25),
              Semantics(
                container: true,
                button: true,
                label: context.l10n.commonClose,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _handleUserDismiss,
                  child: SizedBox(
                    width: AppSpacing.space600,
                    height: AppSpacing.space600,
                    child: Center(
                      child: ExcludeSemantics(
                        child: Icon(
                          Icons.close_rounded,
                          size: AppSpacing.space250,
                          color: style.foregroundColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: Transform.translate(offset: Offset(0, _dragOffsetY), child: card),
    );
  }
}

class _AppToastStyle {
  const _AppToastStyle({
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
  name: 'AppToast Tones (Light)',
  size: Size(380, 260),
)
Widget previewAppToastGallery() {
  return Padding(
    padding: const EdgeInsets.all(AppSpacing.space200),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < AppToastTone.values.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: AppSpacing.space100),
          AppToastCard(
            message: 'Sample ${AppToastTone.values[i].name} message',
            tone: AppToastTone.values[i],
            showCloseButton: AppToastTone.values[i] == AppToastTone.warning,
          ),
        ],
      ],
    ),
  );
}
