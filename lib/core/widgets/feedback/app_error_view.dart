import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Flexible, calm Material 3 error UI with optional retry action and subtle
/// reference code label for support reporting.
class AppErrorView extends StatelessWidget {
  const AppErrorView.page({
    required this.failure,
    this.title,
    this.onRetry,
    this.retryLabel,
    super.key,
  }) : _isInline = false;

  const AppErrorView.inline({
    required this.failure,
    this.title,
    this.onRetry,
    this.retryLabel,
    super.key,
  }) : _isInline = true;

  final AppFailure failure;
  final String? title;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final bool _isInline;

  IconData _resolveIcon() {
    return switch (failure.type) {
      AppFailureType.network || AppFailureType.timeout => Icons.cloud_off,
      AppFailureType.unauthorized ||
      AppFailureType.forbidden => Icons.lock_outline,
      AppFailureType.notFound ||
      AppFailureType.validation ||
      AppFailureType.server ||
      AppFailureType.parse ||
      AppFailureType.unexpected => Icons.info_outline,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;
    final resolvedTitle = title ?? l10n.errorTitleFriendly;
    final resolvedMessage = failure.toLocalizedMessage(l10n);
    final resolvedRetryLabel = retryLabel ?? l10n.commonRetry;
    final displayCode = failure.displayCode;

    if (_isInline) {
      return Semantics(
        liveRegion: true,
        container: true,
        child: Card(
          color: colorScheme.surfaceContainerLow,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.mediumBorder,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space200),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _FriendlyIconBadge(icon: _resolveIcon()),
                const SizedBox(width: AppSpacing.space150),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          resolvedTitle,
                          style: context.textTheme.titleSmall
                              ?.withWeight(FontWeight.w600)
                              .withColor(colorScheme.onSurface),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space50),
                      Text(
                        resolvedMessage,
                        style: context.textTheme.bodyMedium?.withColor(
                          colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (displayCode != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.space50),
                        Text(
                          l10n.errorCodeLabel(code: displayCode),
                          style: context.textTheme.labelSmall?.withColor(
                            colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (onRetry != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.space100),
                        AppButton.text(
                          label: resolvedRetryLabel,
                          size: AppButtonSize.small,
                          ensureMinTapTarget: true,
                          leadingIcon: const Icon(Icons.refresh),
                          onPressed: onRetry,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space300),
        child: Semantics(
          liveRegion: true,
          container: true,
          child: Card(
            color: colorScheme.surfaceContainerLow,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.largeBorder,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space300),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _FriendlyIconBadge(icon: _resolveIcon(), isLarge: true),
                  const SizedBox(height: AppSpacing.space200),
                  Semantics(
                    header: true,
                    child: Text(
                      resolvedTitle,
                      style: context.textTheme.titleMedium
                          ?.withWeight(FontWeight.w600)
                          .withColor(colorScheme.onSurface),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space100),
                  Text(
                    resolvedMessage,
                    style: context.textTheme.bodyMedium?.withColor(
                      colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (displayCode != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.space75),
                    Text(
                      l10n.errorCodeLabel(code: displayCode),
                      style: context.textTheme.labelSmall?.withColor(
                        colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (onRetry != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.space250),
                    AppButton.tonal(
                      label: resolvedRetryLabel,
                      ensureMinTapTarget: true,
                      leadingIcon: const Icon(Icons.refresh),
                      onPressed: onRetry,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FriendlyIconBadge extends StatelessWidget {
  const _FriendlyIconBadge({required this.icon, this.isLarge = false});

  final IconData icon;
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final padding = isLarge ? AppSpacing.space200 : AppSpacing.space100;

    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer,
          borderRadius: AppRadius.fullBorder,
        ),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Icon(icon, color: colorScheme.onSecondaryContainer),
        ),
      ),
    );
  }
}

/// Shows a floating, calm M3 [SnackBar] for an [AppFailure] with optional retry.
void showAppErrorSnackBar(
  BuildContext context,
  AppFailure failure, {
  VoidCallback? onRetry,
  String? retryLabel,
}) {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  final baseMessage = failure.toLocalizedMessage(l10n);
  final displayCode = failure.displayCode;
  final message = displayCode == null
      ? baseMessage
      : '$baseMessage (${l10n.errorCodeLabel(code: displayCode)})';

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.mediumBorder,
        ),
        content: Text(message),
        action: onRetry == null
            ? null
            : SnackBarAction(
                label: retryLabel ?? l10n.commonRetry,
                onPressed: onRetry,
              ),
      ),
    );
}

@AppPreview(
  group: 'Core Widgets',
  name: 'AppErrorView Inline',
  size: Size(360, 220),
)
Widget previewAppErrorViewInline() {
  return AppErrorView.inline(
    failure: const AppFailure.network(),
    onRetry: () {},
  );
}
