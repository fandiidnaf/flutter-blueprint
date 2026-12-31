import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/pagination/app_pagination_footer.dart';
import 'package:material_ui/material_ui.dart';

/// Sliver adapter wrapping [AppPaginationFooter] so `CustomScrollView` and
/// `SliverGrid` screens share the same load-more UX as `AppPagedListView`.
class SliverPagedFooter extends StatelessWidget {
  const SliverPagedFooter({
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

  @override
  Widget build(BuildContext context) {
    final footer = AppPaginationFooter(
      isLoadingMore: isLoadingMore,
      hasMore: hasMore,
      failure: failure,
      onRetry: onRetry,
      showEndOfList: showEndOfList,
      padding: padding,
    );
    if (!footer.isVisible) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverToBoxAdapter(child: footer);
  }
}
