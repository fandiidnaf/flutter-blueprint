# `core/di`

Core GetIt service locator and pure core infrastructure registration.

## Files & Responsibilities

- `service_locator.dart`: Exposes `final sl = GetIt.instance;`.
- `core_module.dart`: `registerCoreModule(target, envConfig)` registers pure core singletons (`EnvConfig`, `AppLogger`, `ISessionStore`, `ApiClient`, `ThemeModeCubit`, `LocaleCubit`) without importing `features/` or `navigation/`.
- App-level composition (`initDependencies`) lives in `lib/di/injection.dart`.

## Rules

- Only `di/`, `core/di/`, `features/*/di/`, `navigation/`, and `main_*.dart` may resolve dependencies from `sl`.
- Never call `sl<T>()` inside widgets, repositories, or datasources.
- Register repositories/datasources as `registerLazySingleton` and Blocs/Cubits as `registerFactory`.
