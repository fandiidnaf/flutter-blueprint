# Feature: `example` (Clean Architecture Reference)

Demonstrates Lean 3-Layer Clean Architecture (`domain` / `data` / `presentation` / `di`), nullable DTO Models (`ExampleItemModel`) with strict `JsonParser` -> strict `ExampleItem` entity validation, `safeRepositoryCall` (`dart_either`), `Equatable`, Material 3 theme roles, `l10n`, and friendly error + retry UX (`AppErrorView` with `Code: DATA_FORMAT` & `showAppErrorSnackBar` delegating to `AppToast.showFailure`).

## How It Works

1. **Domain** (`domain/`): Pure Dart `ExampleItem` entity (`id`, `name`, `price` required; `subtitle` optional nullable) and `ExampleRepository` interface.
2. **Data** (`data/`): `ExampleItemModel` keeps all fields nullable and parses via `JsonParser.optional*`, enforcing required fields inside `toEntity()`. `ExampleRemoteDataSource` simulates success, network error, and backend schema drift (`'price': 'invalid-type'`).
3. **Presentation** (`presentation/`): `ExampleCubit` emits `ExampleState`; `ExamplePage` renders list items or `AppErrorView.inline` + `showAppErrorSnackBar`.
4. **DI** (`di/example_module.dart`): Registers datasource, repository (with `AppLogger`), and cubit factory into `GetIt`.
