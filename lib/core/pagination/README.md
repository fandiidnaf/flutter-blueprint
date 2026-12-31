# Pagination Core (`lib/core/pagination/`)

Zero-dependency, pure-Dart pagination contracts tailored for `flutter_bloc` / `Cubit`, `Equatable`, and `LogFieldsConvertible`.

## Files

- `paged_query.dart`: Sealed `PagedQuery` base with `PageQuery` (`?page=0&size=20`) and `OffsetQuery` (`?offset=0&limit=20`).
- `paged_result.dart`: Immutable `PagedResult<T>` with `PagedResult.fromBatch(...)` to infer `hasMore` and `nextQuery` when the backend omits an explicit cursor.
- `app_paging_state.dart`: Immutable `AppPagingState<T>` and `AppPagingStatus` with `canLoadMore` duplicate-request and retry-loop guards plus optional `keySelector` deduplication in `appendPage`.

## Usage

Pair with [`AppPagedListView`](../widgets/pagination/app_paged_list_view.dart) or [`SliverPagedFooter`](../widgets/pagination/sliver_paged_footer.dart). See [`docs/engineering/pagination.md`](../../../docs/engineering/pagination.md) for the full guide.
