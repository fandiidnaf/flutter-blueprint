# `core/storage`

Local persistence and session credential contracts grouped by sensitivity.

## Structure

- `session/`
  - `session_store.dart`: `ISessionStore` interface + `InMemorySessionStore` baseline holding `accessToken`, `userId`, `tenantId`, and `deviceSession`. Swap with `flutter_secure_storage` when implementing persistent auth.
- `prefs/`
  - `prefs_keys.dart`: Centralized key registry & explicit `allowList` for non-sensitive preferences.
  - `prefs_storage.dart`: `IPrefsStorage`, `InMemoryPrefsStorage` (tests), and `SharedPrefsStorage` backed by `SharedPreferencesWithCache` with memoized `init()` and safe in-memory fallback.

## Rules & Extension Guidance

- Never store tokens, passwords, PINs, or PII in `SharedPrefsStorage`; use `ISessionStore` backed by encrypted storage.
- Always register every new preference key in `PrefsKeys.allowList`.
- Add local database adapters under `lib/core/database/` if offline-first storage is required (see `ADR/0006`).
