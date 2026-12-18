# Architecture Guide — Lean 3-Layer Clean Architecture

`flutter-blueprint` uses **pure 3-layer Clean Architecture** (`domain`, `data`, `presentation`) organized by **feature vertical slices**, designed to stay readable, testable, and free of speculative abstractions.

---

## 1. Core Stack

| Concern | Choice | Notes |
| --- | --- | --- |
| Framework | Flutter `3.50.1` / Dart `3.14.0` | Pinned via `.fvmrc` |
| State Management | `flutter_bloc` + `bloc` | Cubit for simple flows; Bloc for multi-event/transformer orchestration |
| Dependency Injection | `get_it` | Composition roots only (`core/di`, `di/`, `features/*/di`) |
| Navigation | `go_router` | Typed `AppRoute` helpers + `AuthSessionNotifier` redirect |
| Networking | `dio` | Multi-host `ApiHost` + interceptors in `core/network/` |
| Functional Error Type | `dart_either` | `Either<AppFailure, T>` in Repositories & UseCases |
| Equality | `equatable` | Pure Dart equality for Entities, Failures, States, Events (no `freezed`) |
| Serialization | Manual `fromJson` / `toJson` | Type-checked `JsonParser` helpers in `core/utils/` (no `json_serializable`) |
| Assets & Fonts | `flutter_gen_runner` + `build_runner` | Only permitted `build_runner` generator |
| Localization | `flutter_localizations` + `intl` + `gen-l10n` | Generated to `lib/l10n/gen/` (`en` template + `id`) |

---

## 2. Layer Rules & Data Flow

```text
Page/Widget ─▶ Bloc/Cubit ─▶ [Optional UseCase] ─▶ Repository (interface)
                                                        ▲
                                                        │ implements
                                                  RepositoryImpl ─▶ DataSource ─▶ ApiClient (Dio)
```

### Domain Layer (`features/<f>/domain/`)
- **Pure Dart only**: no imports from `flutter/*`, `material_ui`, `dio`, `get_it`, `go_router`, or `data/`.
- **Entities**: immutable `const` classes extending `Equatable`.
- **UseCases are optional**:
  - Create a UseCase (`<Verb><Noun>UseCase`) **only** when multi-step orchestration, cross-repository coordination, or domain validation exists.
  - For simple CRUD/fetch, `Bloc`/`Cubit` calls the abstract `Repository` directly.

### Data Layer (`features/<f>/data/`)
- **DataSources throw typed exceptions**:
  - Remote/local datasources call `ApiClient` (or storage) and throw `NetworkException` on transport/HTTP/parse failures.
  - DataSources do **not** return `Either` and do **not** construct domain entities.
- **Models (DTOs)**:
  - All properties on `*Model` classes MUST be **nullable** (`String?`, `int?`, etc.) so JSON deserialization mirrors backend payloads faithfully.
  - Parse via `JsonParser.optional*` in `fromJson(Map<String, dynamic>)` and enforce domain invariants inside `toEntity()` using `JsonParser.requireField(...)`.
  - Never leak DTOs outside `data/`.
- **Repositories (`*RepositoryImpl`)**:
  - Wrap calls in `safeRepositoryCall(..., logger: logger)` to log technical diagnostics and return `Left(AppFailure.*)` (including `AppFailure.parse` with code `DATA_FORMAT`) or `Right(entity)`.

### Presentation Layer (`features/<f>/presentation/`)
- **Prefer Cubit** for simple flows; **use Bloc** for complex event transformers/debouncing or multi-input orchestration.
- **Async Emit Safety**: On any `Cubit` with `async` methods, mix in `SafeEmitMixin<State>` (`lib/core/bloc/safe_emit_mixin.dart`), emit via `safeEmit(...)` after `await`, and check `if (isClosed) return;` before subsequent async steps; on `Bloc`, check `if (emit.isDone || isClosed) return;` after `await` (enforced by `avoid_unsafe_emit_after_await` in `app_lints`).
- **Single immutable State** extending `Equatable` (typically `status` enum + data + `AppFailure`) and implementing `LogFieldsConvertible` (`toLogFields()`) so `AppBlocObserver` logs clean per-field state diffs (enforced by `log_fields_convertible` in `app_lints`).
- Dispatch initial loads inside the route's `BlocProvider(create: (_) => sl<MyCubit>()..load())`, never inside `Widget.build`.
- Keep `pages/*_page.dart` focused on screen composition and split reusable sections into `presentation/widgets/`.

---

## 3. Dependency Injection (`get_it`)

- Central locator in `lib/core/di/service_locator.dart`: `final sl = GetIt.instance;`.
- Pure core infrastructure lives in `lib/core/di/core_module.dart` (`registerCoreModule`), while app assembly lives in `lib/di/injection.dart` (`initDependencies`) so `lib/core/` never imports `features/` or `navigation/`.
- Lifecycles: `registerLazySingleton` for repositories, datasources, storage, and services; `registerFactory` for Blocs/Cubits.
- **Scope restriction**: Enforced by `restricted_imports` (`di/`, `core/di/`, `features/*/di/`, `navigation/`, and `main_*.dart` only).

---

## 4. Multi-Host Networking (`dio`)

- `ApiHost` (`lib/core/config/api_host.dart`) models target backend services (`main`, `auth`, `assets`; extend per project).
- `ApiClient` (`lib/core/network/api_client.dart`) attaches modular interceptors:
  1. `BaseUrlInterceptor`: resolves `options.baseUrl` from `ApiHost` + `EnvConfig` (`lib/core/network/interceptors/`)
  2. `AuthHeaderInterceptor`: injects `X-App-ID`, `Authorization: Bearer <token>`, `X-User-ID`, `X-Tenant-ID`, `X-Device-Session` (`lib/core/network/interceptors/`)
  3. `NetworkLoggingInterceptor`: copy-friendly borderless console logging in dev/staging + always-on sanitized in-memory buffer capture (`lib/core/network/logging/` with `CurlFormatter` and `StackTraceCleaner`)
  4. `SessionErrorInterceptor`: triggers `onUnauthorized` on HTTP `401` (`lib/core/network/interceptors/`)
  5. `mapDioException` (`lib/core/network/dio_error_mapper.dart`): normalizes `DioException` -> `NetworkException`

---

## 5. Navigation (`go_router`)

- Per-feature route modules live under `lib/navigation/routes/<feature>_routes.dart` (`abstract final class <Feature>Routes` with `static const AppRoute` descriptors + typed `go*`/`push*` helpers).
- `lib/navigation/config/app_route.dart` provides `AppRoute` + `NavigationContextExt` (`goRoute`, `pushRoute`, `pushReplacementRoute`, `replaceRoute`, `popRoute`).
- `AppRouter` (`lib/navigation/app_router.dart`) composes the adaptive `StatefulShellRoute.indexedStack` (`MainShellPage`) and centralized `AuthSessionNotifier` redirect hook.

---

## 6. Platform & Vendor Abstractions (`core/services/`)

`lib/core/services/` starts documentation-only until a platform integration is added.
When adding a service (Firebase, Analytics, Biometrics, Hardware SDK, etc.), create `lib/core/services/<service>/` with separate interface (`I<Name>Service`), implementation, and `Noop*Impl` files wired in `core_module.dart`.
Prefer built-in Flutter APIs first, vetted pub packages second, and **`jnigen` / `ffigen`** over `MethodChannel` when custom native bridges are required.

---

## 7. Environments & Flavors

| Environment | Entrypoint | Android `applicationIdSuffix` | Config File |
| --- | --- | --- | --- |
| `dev` | `lib/main_dev.dart` | `.dev` | `.config/dev.json` |
| `staging` | `lib/main_staging.dart` | `.staging` | `.config/staging.json` |
| `prod` | `lib/main_prod.dart` | *(none)* | `.config/prod.json` |
