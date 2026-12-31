import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/pagination/app_paging_state.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_empty_view.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_error_view.dart';
import 'package:flutter_blueprint/core/widgets/pagination/app_pagination_footer.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Decoupled, controller-free paginated `ListView.separated` inspired by
/// `infinite_scroll_pagination` v5 (`state` + `onLoadMore` +
/// `invisibleItemsThreshold`).
///
/// Handles initial loading, initial error + retry, empty state, pull-to-refresh,
/// automatic post-frame load-more triggering near the end of loaded items,
/// load-more error retry (without infinite retry loops), and optional
/// end-of-list caption.
class AppPagedListView<T> extends StatefulWidget {
  const AppPagedListView({
    required this.state,
    required this.itemBuilder,
    required this.onLoadMore,
    this.separatorBuilder,
    this.onRefresh,
    this.onRetryInitial,
    this.onRetryLoadMore,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.emptyTitle,
    this.emptySubtitle,
    this.padding = const EdgeInsets.all(AppSpacing.space200),
    this.controller,
    this.physics = const AlwaysScrollableScrollPhysics(),
    this.invisibleItemsThreshold = 3,
    this.showEndOfList = true,
    super.key,
  }) : assert(
         invisibleItemsThreshold >= 0,
         'invisibleItemsThreshold must be >= 0',
       );

  final AppPagingState<T> state;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final IndexedWidgetBuilder? separatorBuilder;
  final VoidCallback onLoadMore;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onRetryInitial;
  final VoidCallback? onRetryLoadMore;
  final WidgetBuilder? loadingBuilder;
  final WidgetBuilder? emptyBuilder;
  final Widget Function(BuildContext context, AppFailure failure)? errorBuilder;
  final String? emptyTitle;
  final String? emptySubtitle;
  final EdgeInsetsGeometry padding;
  final ScrollController? controller;
  final ScrollPhysics physics;

  /// Number of trailing items remaining before [onLoadMore] triggers.
  final int invisibleItemsThreshold;

  /// Displays a subtle localized end-of-list label when `!hasMore`.
  final bool showEndOfList;

  @override
  State<AppPagedListView<T>> createState() => _AppPagedListViewState<T>();
}

class _AppPagedListViewState<T> extends State<AppPagedListView<T>> {
  bool _loadMoreScheduled = false;

  void _maybeScheduleLoadMore(int index) {
    final paging = widget.state;
    if (!paging.canLoadMore || _loadMoreScheduled) return;

    final thresholdIndex = (paging.items.length - widget.invisibleItemsThreshold)
        .clamp(0, paging.items.length);
    if (index < thresholdIndex) return;

    _loadMoreScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMoreScheduled = false;
      if (!mounted) return;
      if (widget.state.canLoadMore) {
        widget.onLoadMore();
      }
    });
  }

  Widget _wrapRefresh(Widget child) {
    final onRefresh = widget.onRefresh;
    if (onRefresh == null) return child;
    return RefreshIndicator(onRefresh: onRefresh, child: child);
  }

  @override
  Widget build(BuildContext context) {
    final paging = widget.state;

    if (paging.isInitialLoading) {
      final loadingWidget =
          widget.loadingBuilder?.call(context) ??
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.space600),
            child: Center(child: CircularProgressIndicator()),
          );
      return _wrapRefresh(
        ListView(
          controller: widget.controller,
          physics: widget.physics,
          padding: widget.padding,
          children: <Widget>[loadingWidget],
        ),
      );
    }

    if (paging.status == AppPagingStatus.failure && paging.items.isEmpty) {
      final failure = paging.initialFailure ?? const AppFailure.unexpected();
      final errorWidget =
          widget.errorBuilder?.call(context, failure) ??
          AppErrorView.inline(
            failure: failure,
            onRetry: widget.onRetryInitial ?? widget.onLoadMore,
          );
      return _wrapRefresh(
        ListView(
          controller: widget.controller,
          physics: widget.physics,
          padding: widget.padding,
          children: <Widget>[errorWidget],
        ),
      );
    }

    if (paging.isEmpty) {
      final emptyWidget =
          widget.emptyBuilder?.call(context) ??
          AppEmptyView(
            title: widget.emptyTitle,
            subtitle: widget.emptySubtitle,
            scrollable: true,
          );
      return _wrapRefresh(emptyWidget);
    }

    final footer = AppPaginationFooter(
      isLoadingMore: paging.isLoadingMore,
      hasMore: paging.hasMore,
      failure: paging.loadMoreFailure,
      onRetry: widget.onRetryLoadMore ?? widget.onLoadMore,
      showEndOfList: widget.showEndOfList,
    );
    final showFooter = footer.isVisible;
    final totalCount = paging.items.length + (showFooter ? 1 : 0);

    return _wrapRefresh(
      ListView.separated(
        controller: widget.controller,
        physics: widget.physics,
        padding: widget.padding,
        itemCount: totalCount,
        separatorBuilder: (context, index) {
          if (showFooter && index >= paging.items.length - 1) {
            return const SizedBox(height: AppSpacing.space100);
          }
          return widget.separatorBuilder?.call(context, index) ??
              const SizedBox(height: AppSpacing.space100);
        },
        itemBuilder: (context, index) {
          if (showFooter && index == paging.items.length) {
            return footer;
          }
          _maybeScheduleLoadMore(index);
          return widget.itemBuilder(context, paging.items[index], index);
        },
      ),
    );
  }
}

@AppPreview(
  group: 'Core Pagination',
  name: 'AppPagedListView Loaded (Light)',
  size: Size(360, 400),
)
Widget previewAppPagedListViewLoaded() {
  return AppPagedListView<String>(
    state: const AppPagingState<String>(
      status: AppPagingStatus.loaded,
      items: <String>['Item #1', 'Item #2', 'Item #3'],
      hasMore: false,
    ),
    onLoadMore: () {},
    itemBuilder: (context, item, index) => Card(
      child: ListTile(title: Text(item)),
    ),
  );
}
