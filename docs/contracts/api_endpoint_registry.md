# API Endpoint Registry

Central, **code-verified** registry mapping every remote API endpoint consumed by the app from **UI / Navigation -> BLoC/Cubit -> UseCase -> Repository -> DataSource -> Backend Host/Path -> JSON Models -> Error Handling**.

> **Maintainer Rule**: Every change that introduces, alters, or switches a `DataSource` from dummy/local data to `ApiClient` MUST update this registry (Quick Index + feature section) and keep it aligned with feature `README.md` / contract files.

---

## Quick Index

| Feature | DataSource Method | HTTP Method & Path | Host (`ApiHost`) | Auth | Status |
| --- | --- | --- | --- | --- | --- |
| `example` | `ExampleRemoteDataSource.fetchItems()` | `GET /v1/examples` | `ApiHost.main` | Optional / Template | Reference Skeleton |

---

## 1. `example` Feature (Reference Skeleton)

### 1.1 Fetch Example Items (`GET /v1/examples`)

- **Host & Endpoint**: `ApiHost.main` — `GET /v1/examples` (note: template feature includes stub/example data source wiring in `lib/features/example/` until connected to your real API).
- **UI Trigger**: Opening `/example` (`ExampleRoutes.root`) instantiates `ExampleCubit` and triggers `loadItems()`.
- **Presentation -> Domain -> Data**:
  - `ExampleCubit.loadItems()` (`lib/features/example/presentation/cubit/example_cubit.dart`)
  - `ExampleRepository.getItems()` (`lib/features/example/domain/repository/example_repository.dart`)
  - `ExampleRepositoryImpl.getItems()` wraps call in `safeRepositoryCall(..., logger: ...)` returning `Either<AppFailure, List<ExampleItem>>`
- **Model Mapping**:
  - `ExampleItemModel.fromJson(Map<String, dynamic>)` parses nullable DTO fields via `JsonParser.optionalString(...)` and validates domain invariants in `toEntity()` via `JsonParser.requireField(...)`.
- **Error Mapping**:
  - Transport / HTTP errors map through `mapDioException` -> `NetworkException` -> `safeRepositoryCall` -> `AppFailure` (`network`, `server`, `unauthorized`, `parse` with `DATA_FORMAT`).

```mermaid
sequenceDiagram
  participant UI as ExamplePage
  participant Cubit as ExampleCubit
  participant Repo as ExampleRepositoryImpl
  participant DS as ExampleDataSource
  participant API as ApiClient (ApiHost.main)

  UI->>Cubit: loadItems()
  Cubit->>Repo: getItems()
  Repo->>DS: fetchItems()
  DS->>API: GET /v1/examples
  API-->>DS: JSON payload / DioException
  DS-->>Repo: List<ExampleItemModel> / NetworkException
  Repo-->>Cubit: Either<AppFailure, List<ExampleItem>>
  Cubit-->>UI: ExampleState (loading / loaded / failure)
```
