import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/pagination/app_paging_state.dart';
import 'package:flutter_blueprint/core/pagination/paged_query.dart';
import 'package:flutter_blueprint/core/pagination/paged_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppPagingState', () {
    test('handles full lifecycle, deduplication, and error guard', () {
      const initial = AppPagingState<int>();
      expect(initial.isInitialLoading, isTrue);
      expect(initial.canLoadMore, isFalse);

      final loading = initial.startInitialLoad();
      expect(loading.status, AppPagingStatus.loading);
      expect(loading.isInitialLoading, isTrue);

      final page1 = loading.applyFirstPage(
        PagedResult<int>.fromBatch(
          items: const <int>[1, 2],
          query: const PageQuery(page: 0, size: 2),
        ),
      );
      expect(page1.items, <int>[1, 2]);
      expect(page1.hasMore, isTrue);
      expect(page1.canLoadMore, isTrue);

      final loadingMore = page1.startLoadMore();
      expect(loadingMore.isLoadingMore, isTrue);
      expect(loadingMore.canLoadMore, isFalse);

      final failedMore = loadingMore.failLoadMore(const AppFailure.network());
      expect(failedMore.items, <int>[1, 2]);
      expect(failedMore.loadMoreFailure, isNotNull);
      expect(failedMore.canLoadMore, isFalse);

      final page2 = failedMore.startLoadMore().appendPage(
        PagedResult<int>.fromBatch(
          items: const <int>[2, 3],
          query: const PageQuery(page: 1, size: 2),
          hasMoreOverride: false,
        ),
        keySelector: (item) => item,
      );
      expect(page2.items, <int>[1, 2, 3]);
      expect(page2.hasMore, isFalse);
      expect(page2.loadMoreFailure, isNull);
    });

    test('keepItems keeps existing rows visible during refresh error', () {
      final loaded = const AppPagingState<int>().applyFirstPage(
        const PagedResult<int>(items: <int>[10, 20], hasMore: false),
      );
      final refreshing = loaded.startInitialLoad(keepItems: true);
      expect(refreshing.isRefreshing, isTrue);
      expect(refreshing.items, <int>[10, 20]);

      final failed = refreshing.failInitialLoad(
        const AppFailure.network(),
        keepItems: true,
      );
      expect(failed.status, AppPagingStatus.loaded);
      expect(failed.items, <int>[10, 20]);
      expect(failed.loadMoreFailure, isNotNull);
    });
  });
}
