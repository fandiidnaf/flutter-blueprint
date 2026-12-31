import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/logging/models/log_fields_convertible.dart';
import 'package:flutter_blueprint/core/pagination/paged_query.dart';
import 'package:flutter_blueprint/core/pagination/paged_result.dart';

/// Lifecycle status for paginated list loading.
enum AppPagingStatus { initial, loading, loaded, failure }

/// Immutable, controller-free pagination state inspired by
/// `infinite_scroll_pagination` v5 `PagingState`, tailored for `flutter_bloc`
/// / `Cubit` + `Equatable` + `LogFieldsConvertible`.
class AppPagingState<T> extends Equatable implements LogFieldsConvertible {
  const AppPagingState({
    this.status = AppPagingStatus.initial,
    this.items = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.nextQuery,
    this.initialFailure,
    this.loadMoreFailure,
  });

  final AppPagingStatus status;
  final List<T> items;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isRefreshing;
  final PagedQuery? nextQuery;
  final AppFailure? initialFailure;
  final AppFailure? loadMoreFailure;

  bool get isInitialLoading =>
      (status == AppPagingStatus.initial || status == AppPagingStatus.loading) &&
      items.isEmpty;

  bool get isEmpty => status == AppPagingStatus.loaded && items.isEmpty;

  /// Guards against duplicate requests and infinite error retry loops.
  bool get canLoadMore =>
      status == AppPagingStatus.loaded &&
      hasMore &&
      !isLoadingMore &&
      !isRefreshing &&
      loadMoreFailure == null &&
      nextQuery != null;

  /// Transitions into first-page loading (or refreshing if items already exist).
  AppPagingState<T> startInitialLoad({bool keepItems = false}) {
    if (keepItems && items.isNotEmpty) {
      return AppPagingState<T>(
        status: AppPagingStatus.loaded,
        items: items,
        hasMore: hasMore,
        isLoadingMore: false,
        isRefreshing: true,
        nextQuery: nextQuery,
      );
    }
    return AppPagingState<T>(status: AppPagingStatus.loading);
  }

  /// Replaces [items] with the fetched first page.
  AppPagingState<T> applyFirstPage(PagedResult<T> result) {
    return AppPagingState<T>(
      status: AppPagingStatus.loaded,
      items: List<T>.unmodifiable(result.items),
      hasMore: result.hasMore,
      nextQuery: result.nextQuery,
    );
  }

  /// Records a first-page failure (keeping existing items when refreshing).
  AppPagingState<T> failInitialLoad(
    AppFailure failure, {
    bool keepItems = false,
  }) {
    if (keepItems && items.isNotEmpty) {
      return AppPagingState<T>(
        status: AppPagingStatus.loaded,
        items: items,
        hasMore: hasMore,
        isLoadingMore: false,
        isRefreshing: false,
        nextQuery: nextQuery,
        loadMoreFailure: failure,
      );
    }
    return AppPagingState<T>(
      status: AppPagingStatus.failure,
      initialFailure: failure,
    );
  }

  /// Marks a subsequent page request as in-flight.
  AppPagingState<T> startLoadMore() {
    return AppPagingState<T>(
      status: status,
      items: items,
      hasMore: hasMore,
      isLoadingMore: true,
      isRefreshing: false,
      nextQuery: nextQuery,
    );
  }

  /// Appends [result.items] onto [items], optionally deduplicating via
  /// [keySelector] (prevents duplicate rows if server data shifted mid-scroll).
  AppPagingState<T> appendPage(
    PagedResult<T> result, {
    Object? Function(T item)? keySelector,
  }) {
    final List<T> merged;
    if (keySelector == null) {
      merged = List<T>.unmodifiable(<T>[...items, ...result.items]);
    } else {
      final seenKeys = <Object?>{for (final item in items) keySelector(item)};
      final buffer = <T>[...items];
      for (final item in result.items) {
        if (seenKeys.add(keySelector(item))) {
          buffer.add(item);
        }
      }
      merged = List<T>.unmodifiable(buffer);
    }

    return AppPagingState<T>(
      status: AppPagingStatus.loaded,
      items: merged,
      hasMore: result.hasMore,
      isLoadingMore: false,
      isRefreshing: false,
      nextQuery: result.nextQuery,
    );
  }

  /// Records a failure on a subsequent page without losing loaded items.
  AppPagingState<T> failLoadMore(AppFailure failure) {
    return AppPagingState<T>(
      status: AppPagingStatus.loaded,
      items: items,
      hasMore: hasMore,
      isLoadingMore: false,
      isRefreshing: false,
      nextQuery: nextQuery,
      loadMoreFailure: failure,
    );
  }

  @override
  Map<String, Object?> toLogFields() => <String, Object?>{
    'status': status.name,
    'itemCount': items.length,
    'hasMore': hasMore,
    'isLoadingMore': isLoadingMore,
    'isRefreshing': isRefreshing,
    'hasInitialFailure': initialFailure != null,
    'hasLoadMoreFailure': loadMoreFailure != null,
  };

  @override
  List<Object?> get props => <Object?>[
    status,
    items,
    hasMore,
    isLoadingMore,
    isRefreshing,
    nextQuery,
    initialFailure,
    loadMoreFailure,
  ];
}
