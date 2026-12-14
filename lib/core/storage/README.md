# `core/storage`

Local persistence and session credential contracts.

## Files & Responsibilities

- `session_store.dart`: `ISessionStore` interface + `InMemorySessionStore` baseline holding `accessToken`, `userId`, `tenantId`, and `deviceSession`.

## Extension Guidance

- Swap or decorate `InMemorySessionStore` with `flutter_secure_storage` / `shared_preferences` in `lib/core/di/core_module.dart` when adding persistent auth.
- Add local database adapters under `lib/core/storage/database/` if offline-first storage is required.
