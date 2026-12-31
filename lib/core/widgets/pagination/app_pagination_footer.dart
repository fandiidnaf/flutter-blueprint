import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Standalone pagination footer showing load-more progress, compact inline
/// retry on error, or an optional end-of-list caption.
///
/// Reused by `AppPagedListView` and `SliverPagedFooter`.
class AppPaginationFooter extends StatelessWidget {
  const AppPaginationFooter({
    required this.isLoadingMore,
    required this.hasMore,
    this.failure,
    this.onRetry,
    this.showEndOfList = true,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.space200,
      vertical: AppSpacing.space200,
    ),
    super.key,
  });

  final bool isLoadingMore;
  final bool hasMore;
  final AppFailure? failure;
  final VoidCallback? onRetry;
  final bool showEndOfList;
  final EdgeInsetsGeometry padding;

  bool get isVisible =>
      isLoadingMore || failure != null || (!hasMore && showEndOfList);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    if (isLoadingMore) {
      return Semantics(
        liveRegion: true,
        container: true,
        label: l10n.paginationLoadingMore,
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.space125),
              Text(
                l10n.paginationLoadingMore,
                style: context.textTheme.bodySmall?.withColor(
                  extendedColors.onBackground,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (failure != null) {
      final message = failure!.toLocalizedMessage(l10n);
      return Semantics(
        liveRegion: true,
        container: true,
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                message.isNotEmpty ? message : l10n.paginationLoadMoreFailed,
                style: context.textTheme.bodySmall?.withColor(
                  colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...<Widget>[
                const SizedBox(height: AppSpacing.space100),
                AppButton.outlined(
                  label: l10n.commonRetry,
                  size: AppButtonSize.small,
                  ensureMinTapTarget: true,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (!hasMore && showEndOfList) {
      return Padding(
        padding: padding,
        child: Text(
          l10n.paginationEndOfList,
          style: context.textTheme.bodySmall?.withColor(
            extendedColors.onBackground,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

@AppPreview(
  group: 'Core Pagination',
  name: 'AppPaginationFooter Loading More',
  size: Size(360, 80),
)
Widget previewAppPaginationFooterLoading() {
  return const AppPaginationFooter(isLoadingMore: true, hasMore: true);
}

@AppPreview(
  group: 'Core Pagination',
  name: 'AppPaginationFooter Error Retry',
  size: Size(360, 120),
)
Widget previewAppPaginationFooterError() {
  return AppPaginationFooter(
    isLoadingMore: false,
    hasMore: true,
    failure: const AppFailure.network(),
    onRetry: () {},
  );
}
