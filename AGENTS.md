# AGENTS.md — `flutter_blueprint`

Operating contract for engineers and AI agents working in `flutter-blueprint` (and downstream projects bootstrapped from it).
Keep changes **simple, readable, and scalable**—avoid speculative abstractions and over-engineering.

## Toolchain & Stack

- **SDK**: Flutter `3.50.1` / Dart `3.14.0` (pinned via `.fvmrc`; always use `fvm flutter ...` / `fvm dart ...`).
- **UI**: Built-in Material 3 (`package:material_ui/material_ui.dart`) — Light + Dark theme template.
- **Core Stack**: `flutter_bloc` (`bloc`), `get_it`, `go_router`, `dio`, `dart_either`, `equatable`.
- **i18n**: Official Flutter `gen-l10n` (`l10n.yaml`, ARB templates in `lib/l10n/`, generated to `lib/l10n/gen/`).
- **Codegen Policy**: **Do NOT add `freezed`, `json_serializable`, `injectable`, or `auto_route`**. `build_runner` is permitted **only** for `flutter_gen_runner` (assets/fonts).
- **Flavors / Entrypoints**: 3 environments (`dev`, `staging`, `prod`) via `lib/main_{dev,staging,prod}.dart` and `--dart-define-from-file=.config/<env>.json`.

## Project Layout

```text
lib/
├─ app.dart                      # BlueprintApp, MaterialApp.router, ThemeModeCubit, LocaleCubit
├─ main_dev.dart / main_staging.dart / main_prod.dart
├─ l10n/                         # app_en.arb (template), app_id.arb, gen/
├─ di/injection.dart             # App-level GetIt composition root
├─ core/
│  ├─ bloc/                      # SafeEmitMixin for async Cubit safety
│  ├─ config/                    # EnvConfig, LoggingConfig, AppFlavor, ApiHost
│  ├─ di/                        # service_locator.dart & registerCoreModule
│  ├─ error/                     # AppFailure, NetworkException, NetworkErrorNotifier, safeRepositoryCall
│  ├─ extensions/                # context.textTheme, context.colorScheme, context.l10n, TextStyleExt
│  ├─ logging/                   # AppLogger, ILogBuffer, LogRedactor, AppBlocObserver, AppUserActionTracker
│  ├─ network/                   # Dio ApiClient, ApiTimeoutProfile, ApiEnvelope, interceptors/, logging/
│  ├─ pagination/                # PagedQuery, PagedResult, AppPagingState (zero-dep pagination core)
│  ├─ services/                  # Platform/vendor interfaces (I*Service) & Noop/Impl
│  ├─ storage/                   # session/ (ISessionStore) & prefs/ (PrefsStorage, PrefsKeys)
│  ├─ theme/                     # M3 ColorScheme (light/dark), AppExtendedColors, AppSpacing, AppRadius, AppMotion
│  ├─ utils/                     # JsonParser, EmailValidator, repaint_boundary_capture, AppLogger barrel
│  └─ widgets/                   # Reusable Material 3 widgets, overlays/, feedback/, inputs/, pagination/ & @AppPreview
├─ features/
│  └─ <feature>/
│     ├─ domain/                 # entity/ (Equatable), repository/ (abstract), [usecase/] (optional)
│     ├─ data/                   # datasource/ (throws NetworkException), model/ (manual JSON), repository/ (*Impl -> Either)
│     ├─ presentation/           # bloc/ or cubit/, pages/, widgets/
│     └─ di/                     # <feature>_module.dart
└─ navigation/                   # GoRouter config, AuthSessionNotifier, adaptive shell, per-feature routes
```

## Non-Negotiable Rules

1. **Pure 3-Layer Clean Architecture**:
   - `domain/` is pure Dart (no Flutter, Dio, GetIt, GoRouter, Bloc, or `data/` imports).
   - `usecase/` is **optional**—create a UseCase only when business validation or multi-step orchestration exists; simple CRUD calls the `Repository` interface directly from `Bloc`/`Cubit`.
   - **Async Emit Safety & Logging Models**: On `Cubit` with `async` methods, mix in `SafeEmitMixin<State>` (`lib/core/bloc/safe_emit_mixin.dart`) and emit via `safeEmit(...)` (`avoid_unsafe_emit_after_await`); on `Bloc`, check `if (emit.isDone || isClosed) return;` after `await`. Implement `LogFieldsConvertible` (`toLogFields()`) on every `Equatable` domain entity and BLoC/Cubit state/event (`log_fields_convertible`).
   - Features MUST NOT import other features directly; cross-feature state/contracts live in `lib/core/`.
   - `get_it` (`sl`) is resolved only in DI/composition roots, navigation, and `main_*.dart`—never inside widgets, repositories, or datasources.
2. **Material 3 Native Only**:
   - Use standard `Text(...)` with `context.textTheme.*` and `context.colorScheme.*` (plus `.withColor(...)` / `.withWeight(...)`). **Never** build custom `AppText` wrappers.
   - Follow official M3 Spacing (`AppSpacing`, 8dp scale) and M3 Shape (`AppRadius`) tokens—no magic numbers or hardcoded `Color(...)` in UI widgets.
   - **Motion & Animation Rule**: Keep motion snappy and purposeful (`AppMotion` tokens in `100–300ms`, `lib/core/widgets/motion/app_animated_*.dart`, `AppPageTransitions`). Always respect `MediaQuery.disableAnimationsOf(context)` via `AppMotion.resolveDuration` / `AppMotion.isReducedMotion`.
   - All user-facing strings must live in `lib/l10n/*.arb` and be read via `context.l10n`.
   - **Edge-to-Edge & SafeArea Rule**: App runs edge-to-edge (`SystemUiMode.edgeToEdge`) with transparent Light/Dark `SystemUiOverlayStyle`. **Never** wrap an outer `Scaffold` in `SafeArea`; keep backgrounds flowing behind system bars while placing `SafeArea` inside `Scaffold.body` (or bottom bar `SafeArea(top: false)`).
   - **Native Adaptive Back Icon Rule**: Top headers and `AppBar` back buttons MUST use Flutter's built-in adaptive **`BackButton`** or **`BackButtonIcon()`** (wrapped in `ExcludeSemantics` inside an `IconButton` with a localized `tooltip:` and `>= 48×48dp` target). Never export custom back-arrow SVGs or hardcode `Icons.arrow_back` / `CupertinoIcons.back` in top headers so Android and iOS render native platform back icons.
   - **Figma `HUG` / `FIXED` / `FILL`, Inputs, Overlays & Validation Rule**:
     - Use natural `Padding` / intrinsic sizing for `"HUG"` nodes, fixed dimensions only for `"FIXED"` nodes, and `Expanded`/`stretch` for `"FILL"`.
     - Always use shared `AppTextFormField` widgets instead of raw `TextField`; pass explicit `textInputAction:` on editable fields (`text_field_input_action`), provide `inputFormatters:` + `validator:`/`errorText:` on numeric/phone fields (`numeric_input_validation`), use `FormErrorScrollHelper` to reveal off-screen errors smoothly, and animate sheet chevrons with `AppAnimatedChevron`.
     - Always route modals and notifications through `AppBottomSheet` / `AppSelectionBottomSheet`, `AppDialog` / `AppExitConfirmationDialog`, and `AppToast` (`toastification` restricted to `core/widgets/feedback/` & `app.dart`; raw `SnackBar`/`ScaffoldMessenger` blocked everywhere by `avoid_raw_modals_and_snackbars`).
     - For infinite-scroll / paginated lists, reuse `lib/core/pagination/` (`PageQuery`, `OffsetQuery`, `PagedResult`, `AppPagingState`) with `AppPagedListView` or `SliverPagedFooter` (`prefer_app_paged_list_view`, `WARNING`; see `docs/engineering/pagination.md`).
   - **Observability Rule**: Never call `print`, `debugPrint*`, or `dart:developer` outside `lib/core/logging/` (`avoid_raw_logging_calls`). Route logs through `AppLogger`, `ILogBuffer`, `AppRouteObserver`, `AppBlocObserver`, `AppUserActionTracker`, and `NetworkLoggingInterceptor`.
   - **Accessibility Rule (4 Pillars)**:
     - Mark headings with `Semantics(header: true)`, dynamic error containers with `Semantics(liveRegion: true, container: true)`, icon-only controls with `tooltip:` / `semanticsLabel:`, decorative icons/SVGs with `excludeFromSemantics: true` / `ExcludeSemantics`, and custom tabs with `MergeSemantics` + `SemanticsRole`.
     - Standard interactive controls must be at least `48×48dp` (`kMinInteractiveDimension`), except intentionally compact controls (`QuantityStepper`, `SegmentedTabSwitch`).
     - Keep root `0.85–2.0` text-scaling clamp without feature overrides.
     - Assert `expectAccessibilityGuidelines(tester)` in interactive page/widget tests.
3. **English Naming & Anti-Redundancy Rules**:
   - All feature folders, file names, classes, enums, methods, variables, and route descriptors MUST be in English.
   - Never duplicate helpers, formatters, validators, or UI widgets across features; promote shared code (`>= 2` features) to `lib/core/`. All remote datasources and `lib/core/network/` helpers MUST unwrap `{status, data, error_message}` responses through `ApiEnvelope` (`prefer_api_envelope`, `ERROR`).
   - **Numeric Types for Money & Rates**: Use `int` by default for whole-currency amounts/balances/fees/prices (64-bit signed on mobile), reserve `BigInt` strictly for overflow-safe calculator/expression arithmetic, and use `double` only for percentages/rates. Use `.ceil()` when converting percentage-based fees to whole currency units and `.round()` when converting floating-point JSON amounts into `int` entities.
4. **Native Interop**:
   - Prefer built-in Flutter APIs first, then vetted pub packages, then **`jnigen` / `ffigen`** over `MethodChannel` when custom native bridges are required (see `docs/engineering/native-interop.md`).
   - **Mandatory Latest Official Web Docs Verification**: Before adding, upgrading, or removing configuration for ANY plugin (Android, iOS, or Dart API), verify both live official web docs across the full web (package docs site, GitHub releases/issues, Apple/Android/Firebase docs) and the plugin's actual native source under `~/.pub-cache/hosted/pub.dev/<pkg>-<ver>/` to catch cross-plugin interactions (`UIScene`, SPM bridging headers, delegate ordering).
5. **Network & Reference Repo Safety**:
   - Never run `curl` or ad-hoc HTTP requests against remote production/staging hosts.
   - Treat optional upstream/downstream local reference repos (`.config/local_refs.env`) strictly read-only.
6. **Git, Docs & Modularity Hygiene**:
   - **Never run `git commit` automatically** unless explicitly asked by the user.
   - Follow Conventional Commits grouped per logical section (`feat(scope): ...`, `chore(scope): ...`).
   - Write ephemeral plans/notes in `temp/` (git-ignored).
   - **Per-Folder `README.md` Rule**: Every folder under `lib/core/*`, `lib/navigation/`, and every `lib/features/<feature>/` root MUST contain a concise `README.md`.
   - **Services Subfolder Rule**: Group each platform/vendor service under `lib/core/services/<service>/` with separate interface and implementation files.
   - **Subfolder Grouping Rule**: Whenever a folder across `lib/core/*`, `lib/features/<feature>/domain/{entity,repository,usecase}`, `lib/features/<feature>/data/{datasource,model,repository}`, `lib/features/<feature>/presentation/{bloc,cubit,pages,widgets}`, or `lib/navigation/*` reaches `>= 4` Dart files across `>= 2` distinct topics, group into `<topic>/` subfolders (`>= 2` files per subfolder; multi-flow features may mirror uniform context subfolders across `pages/`) and mirror 1:1 in `test/`.
   - **File Modularization Rule**: Keep one primary public widget or responsibility per file (`~200` lines as a review signal to split).
   - **API Endpoint Registry & Dependency Hygiene**: Any change adding/modifying remote endpoints in a `DataSource` MUST update `docs/contracts/api_endpoint_registry.md`. Follow the strict latest `pub.dev` dependency policy and run `sh tool/check_deps.sh` after `pubspec.yaml` updates.

## Verification Commands

- Analyze & custom lints: `fvm flutter analyze`
- Unit & Widget tests: `fvm flutter test`
- Custom lint tests: `cd packages/app_lints && fvm dart analyze && fvm dart test`
- Dependency audit & lockfile sync: `sh tool/check_deps.sh`
- E2E integration tests: `fvm flutter test integration_test/ -t lib/main_dev.dart --flavor dev --dart-define-from-file=.config/dev.json`
- Generate l10n: `fvm flutter gen-l10n`
- Generate assets/fonts: `fvm dart run build_runner build --delete-conflicting-outputs`

## Loop Verification

- Run `bash scripts/loop/verify.sh fast` (changed files), `commit` (staged + anti-gaming + secret scan), `full` (CI parity), or `status`.
- Enable local Git hooks once with `git config core.hooksPath .githooks`; bypass temporarily via `LOOP_SKIP=1`.
- Keep override flags separated: `LOOP_ALLOW_SUPPRESS=1` (suppressions), `LOOP_ALLOW_TEST_REMOVAL=1` (test skips/deletions), `LOOP_ALLOW_SECRET_FP=1` (verified false-positive secrets only; never disabled by the other flags).
- Use `LOOP_VERBOSE=1` for full logs, `LOOP_TIMING=1` for per-step timing, `LOOP_CHECK_DEPS=1` for `tool/check_deps.sh`, and `LOOP_CHECK_FORMAT=1` for repo-wide format enforcement.
- `verify.sh` emits a deterministic reminder when logic diffs reach `>= 80` lines, `>= 3` logic files, or high-risk paths (`core/network`, `core/storage`, `di/`, `navigation/`, `packages/app_lints`); run a fresh read-only review using `scripts/loop/review-prompt.md` (max 2 rounds).
