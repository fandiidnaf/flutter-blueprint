# ADR-0006: Opt-In Drift Local SQLite & Modular Offline Sync Pattern

- **Status**: Accepted (Reference Pattern — Opt-In for Downstream Apps)
- **Date**: 2026-12-24

## Context

`flutter-blueprint` intentionally keeps base dependencies lean and avoids shipping heavy database or sync engines by default. However, downstream production apps (such as offline-first retail, field-service, or POS apps) frequently need:

1. Persistent, type-safe local caching so critical screens remain usable offline.
2. Reliable offline mutation queueing with idempotent background synchronization.
3. A modular database architecture where multiple features register tables, DAOs, and sync handlers without leaking cross-feature imports or hand-written SQL bugs.

## Decisions

1. **Opt-In Stack for Downstream Apps (`drift` + `drift_flutter` + `internet_connection_checker_plus`)**:
   - When an app requires offline-first persistence, adopt **`drift`** + **`drift_flutter`** (`driftDatabase(name: 'app_local_db')`) backed by Dart native hooks instead of raw string-based `sqflite`.
   - Accept a `QueryExecutor` parameter in `AppDatabase` so unit tests run hermetically against `NativeDatabase.memory()`.
   - Keep `drift` and `drift_dev` **out** of the lean `flutter-blueprint` template until a project actively needs offline SQLite.
2. **`build_runner` Policy Exception for `drift_dev` Only**:
   - In downstream apps adopting Drift, `build_runner` is permitted **only** for `flutter_gen_runner` (assets) and `drift_dev` (type-safe tables, migrations, and `@DriftAccessor` DAOs).
   - `freezed`, `json_serializable`, `injectable`, and `auto_route` remain strictly forbidden (`ADR-0001`).
3. **Scalable Modular Layout (`lib/core/database/` + `lib/core/sync/`)**:
   - **`lib/core/database/`**: Houses `AppDatabase` and domain-grouped subfolders (e.g., `catalog/`, `sync_queue/`) pairing each domain's Drift `Table`, enums, and `@DriftAccessor` DAO. Partition every cached/queued row by `scopeKey` (e.g., `"<appId>:<tenantId>"`) to prevent cross-tenant data leaks.
   - **`lib/core/sync/`**: Houses `OfflineSyncEngine` and the abstract `IOfflineSyncHandler` plugin interface (`jobType` registry). Feature DI modules register handlers into the engine so `core/` never imports `features/`.
4. **Reliability & Sync Queue Rules**:
   - Assign a unique client-generated **`idempotencyKey`** to every queued mutation job before sending.
   - Guard `syncNow()` with a **single-flight mutex** deduplicating concurrent triggers (connectivity restore, app resume, post-online write, manual retry).
   - **Classify errors explicitly** to prevent head-of-line blocking:
     - Transient errors (`noConnection`, `connectionTimeout`, `receiveTimeout`, HTTP `5xx`) keep status `pending` with exponential backoff.
     - Permanent errors (`validation`, `parse`, HTTP `4xx`) mark status `failed` with `lastError` so one invalid record never blocks subsequent queued jobs.
   - Expose reactive Drift streams (e.g., `watchPendingCount(scopeKey)`) for UI status badges or banners.

## Consequences

- **Positive**: `flutter-blueprint` stays lightweight for simple online apps while giving offline-first apps a proven, battle-tested blueprint with zero cross-feature coupling and fast in-memory tests.
- **Trade-offs**: Apps enabling Drift must run `fvm dart run build_runner build --delete-conflicting-outputs` after schema/DAO changes and commit generated `*.g.dart` files.
