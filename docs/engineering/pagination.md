# Pagination Guide (`lib/core/pagination/` & `lib/core/widgets/pagination/`)

Standard zero-dependency pagination foundation for `flutter-blueprint`, inspired by `infinite_scroll_pagination` v5's decoupled `PagingState` architecture and adapted directly to `flutter_bloc` / `Cubit`, `Equatable`, and `LogFieldsConvertible`.

---

## 1. Architecture Flow

```mermaid
flowchart LR
    UI["AppPagedListView<T><br/>(invisibleItemsThreshold = 3)"] -->|"onLoadMore()"| Cubit["Feature Cubit/Bloc<br/>(AppPagingState<T>)"]
    Cubit -->|"state.startLoadMore()"| State["AppPagingState<T><br/>(canLoadMore guard)"]
    Cubit -->|"PageQuery / OffsetQuery"| Repo["Repository -> DataSource"]
    Repo -->|"PagedResult<T>.fromBatch()"| Cubit
    Cubit -->|"appendPage(keySelector:)"| UI
    UI -->|"CustomScrollView / Grid"| Sliver["SliverPagedFooter"]
```

---

## 2. Query Patterns

Use the sealed `PagedQuery` hierarchy to match your backend contract:

| Core Query Class | Query Params | Example Endpoints |
| --- | --- | --- |
| **`PageQuery(page: 0, size: 20)`** | `?page=0&size=20` | Orders, Activity Feeds, Ledger Mutations |
| **`OffsetQuery(offset: 0, limit: 20)`** | `?offset=0&limit=20` | Transactions, Catalog Lists, Search Results |

Use **`PagedResult.fromBatch(items: ..., query: ...)`** to infer `hasMore = items.length >= query.pageSize` and compute `nextQuery` automatically when the backend omits a cursor or `next` URL. Pass `hasMoreOverride` when your API returns an explicit pagination flag or total count.

---

## 3. Cubit Example

```dart
class ItemsCubit extends Cubit<AppPagingState<ItemEntity>>
    with SafeEmitMixin<AppPagingState<ItemEntity>> {
  ItemsCubit(this._repository) : super(const AppPagingState());

  final ItemRepository _repository;

  Future<void> loadInitial({bool refresh = false}) async {
    const query = OffsetQuery(offset: 0, limit: 20);
    safeEmit(state.startInitialLoad(keepItems: refresh));
    final result = await _repository.fetchItems(query);
    if (isClosed) return;
    result.fold(
      ifLeft: (failure) =>
          safeEmit(state.failInitialLoad(failure, keepItems: refresh)),
      ifRight: (page) => safeEmit(state.applyFirstPage(page)),
    );
  }

  Future<void> loadMore() async {
    final nextQuery = state.nextQuery;
    if (!state.canLoadMore || nextQuery == null) return;
    safeEmit(state.startLoadMore());
    final result = await _repository.fetchItems(nextQuery);
    if (isClosed) return;
    result.fold(
      ifLeft: (failure) => safeEmit(state.failLoadMore(failure)),
      ifRight: (page) =>
          safeEmit(state.appendPage(page, keySelector: (e) => e.id)),
    );
  }
}
```

---

## 4. UI Usage

- **Standard vertical list:** Use **`AppPagedListView<T>`** (`lib/core/widgets/pagination/app_paged_list_view.dart`) — wraps `ListView.separated`, `RefreshIndicator`, `AppEmptyView`, `AppErrorView`, automatic post-frame `invisibleItemsThreshold` trigger, and `AppPaginationFooter`.
- **Custom scroll / grid layouts:** Pair `SliverList.separated` / `SliverGrid` with **`SliverPagedFooter`** (`lib/core/widgets/pagination/sliver_paged_footer.dart`).
- **Always pass `keySelector`** in `appendPage` when server rows can shift during infinite scroll (prevents duplicate items).
- **Never loop on error:** `state.canLoadMore` automatically returns `false` while `loadMoreFailure != null`; users retry explicitly via the footer retry button.

---

## 5. Offline-First Catalog vs Infinite Scroll

- **Use `AppPagedListView` (infinite scroll)** for remote feeds, logs, reports, and order lists where only visible pages are needed.
- **For offline-first datasets** (see [ADR-0006](../../ADR/0006-drift-local-database-and-offline-sync.md)), query and paginate locally from SQLite instead of holding thousands of entities in Dart memory.

---

## 6. Custom Lint Enforcement (`prefer_app_paged_list_view`)

`packages/app_lints` registers **`prefer_app_paged_list_view`** (`WARNING`), flagging manual `NotificationListener<ScrollNotification>` wiring or `ListView.builder`/`separated` referencing pagination flags (`hasMore`, `isLoadingMore`, `loadMore`, `onLoadMore`) inside `lib/features/**` and `lib/navigation/**`.
