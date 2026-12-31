---
name: clean-arch-feature
description: Scaffold and verify a new feature vertical slice following Lean 3-Layer Clean Architecture, Material 3, l10n, and GetIt rules.
---

# Scaffold a Lean 3-Layer Clean Architecture Feature

Use this skill whenever creating a new feature under `lib/features/<feature>/` (following `docs/engineering/architecture.md` and `docs/engineering/rules.md`).

## Checklist

1. **English Naming & Core Reuse Check**:
   - Use **English** for the feature folder name (`home`, `auth`, `orders`, `reports`, `settings`), file names, classes, enums, and route names/paths.
   - Check `lib/core/{utils,widgets,extensions}/` before creating helpers or UI widgets; move any logic/UI shared across 2+ features into `lib/core/` to prevent redundancy.
2. **Feature Documentation (`lib/features/<feature>/README.md`)**:
   - Create a concise `README.md` at the feature root explaining the feature's purpose, states/flows, and dependencies.
3. **Domain (`lib/features/<feature>/domain/`) — Pure Dart ONLY**:
   - `entity/`: Immutable `const` classes extending `Equatable` and implementing `LogFieldsConvertible` (`toLogFields()`). Group into semantic subfolders once `>= 4` files span `>= 2` topics (`>= 2` files per subfolder).
   - `repository/`: Abstract repository contract returning `Future<Either<AppFailure, T>>` (`dart_either`). Apply the same `>= 4`-file subfolder grouping rule if repositories grow across multiple sub-flows.
   - `usecase/`: **Create ONLY if** business validation or multi-step orchestration exists. Simple pass-through calls go directly from `Bloc`/`Cubit` to `Repository`.
4. **Data (`lib/features/<feature>/data/`)**:
   - `model/`: DTO classes with **all properties nullable**, strict `JsonParser.optional*` in `fromJson(Map<String, dynamic>)`, `toJson()`, and `toEntity()` enforcing domain non-null invariants via `JsonParser.requireField(...)`.
   - `datasource/`: Remote/local datasources calling `ApiClient` (Dio), unwrapping envelopes exclusively through `ApiEnvelope` (`prefer_api_envelope`, `ERROR`), and throwing `NetworkException` (never return `Either` or leak `Entity`). When integrating or modifying any remote endpoint, update `docs/contracts/api_endpoint_registry.md` (Quick Index + feature section) and `lib/features/<feature>/README.md`.
   - `repository/`: `<Feature>RepositoryImpl` using `safeRepositoryCall(..., logger: logger)` to log parse diagnostics and map `NetworkException` -> `Left(AppFailure.*)` or `Right(entity)`.
   - Apply the same `>= 4` Dart files + `>= 2` topics (`>= 2` files per subfolder) grouping rule to `datasource/`, `model/`, and `repository/` whenever eligible, keeping `<= 3`-file folders flat.
5. **Presentation (`lib/features/<feature>/presentation/`)**:
   - `cubit/` (<= 3 intents, mixing in `SafeEmitMixin<State>` and calling `safeEmit(...)` / `if (isClosed) return;` after `await`) or `bloc/` (complex flows/transformers, checking `if (emit.isDone || isClosed) return;` after `await`) with `Equatable` state (and events) implementing `LogFieldsConvertible` (`toLogFields()`). When a feature has `>= 2` Blocs/Cubits across separate flows, group each into `bloc/<flow>/` or `cubit/<flow>/`.
   - `pages/` & `widgets/`:
     - Keep 1 primary public widget/responsibility per file; extract distinct UI sections out of `pages/*_page.dart` into `presentation/widgets/` (prefer standalone `package:flutter_blueprint/...` files; allow `part`/`part of` selectively only for tightly coupled private page sub-parts; treat `~200` lines as a review signal to split).
     - When any folder across `domain/`, `data/`, or `presentation/` reaches `>= 4` Dart files spanning `>= 2` topics (`entity/`, `datasource/`, `model/`, `repository/`, `bloc/`, `cubit/`, `pages/`, `widgets/`), group into semantic subfolders (mirroring context subfolders 1:1 across `pages/`, `widgets/`, `cubit/`, `entity/`, and `test/`).
     - Keep `Scaffold` edge-to-edge (never wrap outer `Scaffold` in `SafeArea`) and place `SafeArea` *inside* `Scaffold.body`.
     - Use Flutter's built-in adaptive `BackButton` or `BackButtonIcon()` in top headers (never custom back-arrow SVGs or hardcoded `Icons.arrow_back` / `CupertinoIcons.back`).
     - For paginated/infinite-scroll lists, reuse `AppPagingState<T>` with `AppPagedListView<T>` or `SliverPagedFooter` (`prefer_app_paged_list_view`, `WARNING`).
     - Meet the 4 Accessibility pillars: `Semantics(header: true)` on main headings, `Semantics(liveRegion: true)` on error/alert views, `tooltip:`/`semanticsLabel:` on icon-only buttons, `excludeFromSemantics: true` on decorative icons/SVGs paired with text, and `>= 48×48dp` touch targets.
     - Use standard `Text(...)` with `context.textTheme.*` & `context.colorScheme.*` (no `AppText`).
     - Use `AppSpacing.space*`, `AppRadius.*`, and `AppMotion.*` (no raw numbers or hardcoded durations/curves).
     - Always use centralized overlays & feedback (`showAppBottomSheet` / `showAppSelectionBottomSheet`, `showAppDialog` / `showAppConfirmDialog` / `showAppInfoDialog`, and `AppToast.show` / `AppToast.showFailure`) — raw modals and `ScaffoldMessenger` calls are blocked by `avoid_raw_modals_and_snackbars` (`ERROR`).
     - Always pass explicit `textInputAction:` on editable fields (`text_field_input_action`, `ERROR`), pass `inputFormatters:` + `validator:`/`errorText:` on numeric/phone inputs (`numeric_input_validation`, `ERROR`), reuse `EmailValidator`, use `FormErrorScrollHelper` on scrollable forms, and animate picker chevrons with `AppAnimatedChevron`.
     - Put all UI copy in `lib/l10n/*.arb`, accessed via `context.l10n.*`.
     - Never reference `sl` (`GetIt`) inside widgets/pages; inject via `BlocProvider` in route builder.
6. **DI & Navigation**:
   - `lib/features/<feature>/di/<feature>_module.dart`: `registerLazySingleton` for datasources/repositories/usecases, `registerFactory` for Blocs/Cubits, wired into `lib/di/injection.dart`.
   - Register `<Feature>Routes` (`AppRoute` constants + typed `go*`/`push*` helpers + `RouteBase` list) in `lib/navigation/routes/<feature>_routes.dart` and wire it into `lib/navigation/app_router.dart`.
7. **Tests (`test/features/<feature>/` & `integration_test/`)**:
   - **Unit tests**: DTO `fromJson`/`toEntity`, `DataSource` (`NetworkException`), `RepositoryImpl` error mapping, optional UseCases, and `bloc_test` for Cubit/Bloc.
   - **Widget tests**: Page/widget state rendering (`loading`/`success`/`failure`), `BlocListener` snackbar/navigation feedback, `l10n` + Light/Dark rendering, and `expectAccessibilityGuidelines(tester)`.
   - Run `fvm flutter gen-l10n && fvm flutter analyze && fvm flutter test`.
