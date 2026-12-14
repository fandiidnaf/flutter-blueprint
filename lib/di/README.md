# `di`

Application-level GetIt composition root.

## Files & Responsibilities

- `injection.dart`: `initDependencies(EnvConfig)` assembles pure core infrastructure (`registerCoreModule`), `AuthSessionNotifier`, feature DI modules (`registerExampleModule`, etc.), and `AppRouter`.

## Why Separate From `lib/core/di/`

Keeping `initDependencies` in `lib/di/` keeps `lib/core/di/` 100% pure core without importing `lib/features/**` or `lib/navigation/**`.
