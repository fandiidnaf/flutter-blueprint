# Changelog

All notable template updates and generalizations synced into `flutter-blueprint` are documented here.

## [1.4.0] - 2026-12-31

### Added & Synced from `pesantrenqu-mpos-mobile-v2` (`b537e47..cbd050e`)
- **Zero-Dependency Pagination Core & Widgets (`lib/core/pagination/`, `lib/core/widgets/pagination/`):** Added pure-Dart `PagedQuery` (`PageQuery`, `OffsetQuery`), `PagedResult.fromBatch`, `AppPagingState` / `AppPagingStatus` (with `canLoadMore` duplicate/error-loop guards and `keySelector` deduplication), `AppPagedListView`, `AppPaginationFooter`, and `SliverPagedFooter` with `en`/`id` localization, unit/widget/accessibility tests, and [`docs/engineering/pagination.md`](docs/engineering/pagination.md).
- **Reusable Widgets & Core API Hardening:** Added `AppCheckboxTile` (`lib/core/widgets/inputs/app_checkbox_tile.dart`) and `AppGleamBadge` (`lib/core/widgets/motion/app_gleam_badge.dart`) with tests; added `ApiEnvelope.unwrapMap` and empty `error_message` trimming; added `showErrorText`, `hasError`, and non-focusable read-only display guards to `AppTextFormField`; added optional `placeholder` / `errorWidget` slots to `AppNetworkImage`; guarded `AnimatedSize` at `Duration.zero` inside `AppSelectionBottomSheet`.
- **Custom Lints & Dependency Hygiene (`packages/app_lints`, `analysis_options.yaml`):** Expanded `app_lints` from 18 to **20 rules** (15 `ERROR`, 5 `WARNING`) with `prefer_api_envelope` (`ERROR`) and `prefer_app_paged_list_view` (`WARNING`) plus unit tests; enabled `sort_pub_dependencies: true` in both root and `app_lints`, sorted `pubspec.yaml`, and upgraded `dio` to `^5.12.0`.
- **Rules, ADR-0005 & Skills Sync:** Synced Native Adaptive Back Icon (`BackButton`/`BackButtonIcon`), neutralized Money Rounding Policy (`int`/`BigInt`/`double`, `.ceil()`/`.round()`), `presentation/pages/` context subfolder grouping clarification, upstream `flutter_image_compress_common 1.2.0` resolution note in `ADR-0005`, and modernized `AppToast` references in `.agent/skills/{clean-arch-feature,figma-slicing}/SKILL.md`.

## [1.3.0] - 2026-12-25

### Added & Synced from `pesantrenqu-mpos-mobile-v2` (`3152015..b537e47`)
- **Blocking Loader & Pure-Flutter Wave (`lib/core/widgets/`):** Added `AppStaggeredDotsWave` (5-bar reduced-motion-aware loader) and `AppLoadingDialog` (`showAppLoadingDialog`, `runWithAppLoadingDialog`, `AppLoadingDialogListener` using exact `RawDialogRoute` removal so redirects never pop unrelated routes).
- **Version Footer & ISO Date Helper:** Added flavor-aware `AppVersionInfo` / `AppVersionFooter` (`<appTitle> v<version> (<build>) · <flavor>` on non-prod builds) and `DateFormatter.formatIsoDate(DateTime)` (`YYYY-MM-DD`).
- **Conditional Android Release Signing Template:** Updated `android/app/build.gradle.kts` to load `android/key.properties` when present (falling back safely to debug signing on fresh clones), added `android/key.properties.example`, and ignored keystores/secrets in `.gitignore`.
- **Docs & Alignment:** Added opt-in [`docs/engineering/rbac.md`](docs/engineering/rbac.md) pattern guide and aligned `docs/engineering/logging.md` + `ADR-0004` with actual `EnvConfig` / `LoggingConfig` `--dart-define` keys (`ENABLE_LOGGING`, `LOG_OUTPUT`, `LOG_COLOR`, `NET_LOG_*`).

## [1.2.0] - 2026-12-24

### Added & Synced from `pesantrenqu-mpos-mobile-v2` (`e548842..3152015`)
- **Non-Sensitive Preferences Storage (`lib/core/storage/{session,prefs}/`):** Added `shared_preferences` (`^2.5.6`), `PrefsKeys` allow-list, `IPrefsStorage`, `InMemoryPrefsStorage`, and `SharedPrefsStorage` (`SharedPreferencesWithCache` with safe fallback). Split `session_store.dart` into `session/` and wired `ThemeModeCubit` & `LocaleCubit` to persist across restarts.
- **Granular Error & Network Hardening (`lib/core/error/`, `lib/core/network/`):** Split `NetworkExceptionType` & `AppFailureType` (`connectionTimeout`, `sendTimeout`, `receiveTimeout`, `badCertificate`, `cancelled`), added `isClientNetworkIssue` / `isTimeout`, server-first localized messages (`en`/`id`), `NetworkErrorNotifier` (deduplicated root listener in `BlueprintApp`), `ApiTimeoutProfile` (`standard`, `payment`, `upload`), and generic `ApiEnvelope`.
- **Log Redaction Expansion:** Added `password_old`, `password_confirm`, `pin_old`, `pin_confirm`, and `user_pin` to `LogRedactor.defaultBodyKeys`.
- **Unified `AppToast`, Reactive Selection Sheet & Exit Confirmation (`lib/core/widgets/`, `lib/navigation/`):** Added `toastification` (`^3.2.2`), replaced `AppSnackBar` with top-floating `AppToast` (`maxToastLimit: 1`, swipe-to-dismiss, `showPersistent`, `showFailure`), upgraded `AppSelectionBottomSheet` with shimmer loading, pull-to-refresh, and retry states, updated `AppEmptyView` with flattened `LayoutBuilder` `ListView`, and added `AppExitConfirmationDialog` + `PopScope` in `MainShellPage`.
- **Tightened Custom Lints (`packages/app_lints`):** Updated `avoid_raw_modals_and_snackbars` to forbid raw `SnackBar` / `ScaffoldMessenger` / `hideCurrentSnackBar` everywhere in `lib/**`, and updated `restricted_imports` to restrict `package:toastification/` to `lib/core/widgets/feedback/` and `lib/app.dart`.
- **Architecture Reference Docs & Verification Rules:** Added opt-in [`ADR-0006`](ADR/0006-drift-local-database-and-offline-sync.md) (Drift & modular offline sync pattern) and [`docs/engineering/native-interop.md`](docs/engineering/native-interop.md) (`jnigen` Kotlin + `ffigen` Swift bridge guide), expanded `flutter-docs-lookup` & `AGENTS.md` with mandatory live official web docs + `~/.pub-cache` native source verification, and documented native Android/iOS test commands in `docs/engineering/testing.md`.

## [1.1.0] - 2026-12-18

### Added & Synced from `pesantrenqu-mpos-mobile-v2`
- **Structured Observability & Logging (`lib/core/logging/`, `ADR-0004`):** Ported `LoggingConfig`, `AppLogLevel`, `LogFieldsConvertible`, `LogRedactor`, `ILogBuffer` / `InMemoryLogBuffer`, `LogPrinter`, `AppLogger`, `AppBlocObserver`, `AppUserActionTracker`, and `AppRouteObserver`, wired into `bootstrapApp`, `core_module.dart`, and `AppRouter`.
- **Modular Dio Interceptors & Network Logging (`lib/core/network/`):** Split networking into `interceptors/{auth_header,base_url,session_error}_interceptor.dart` and `logging/{curl_formatter,network_logging_interceptor,stack_trace_cleaner}.dart`, plus `postMultipart` and `callerStackExtraKey` support in `ApiClient`.
- **Async Cubit Safety & Utilities:** Added `SafeEmitMixin<State>` (`lib/core/bloc/safe_emit_mixin.dart`), zero-dependency `EmailValidator`, and `captureRepaintBoundaryPng` (`lib/core/utils/`).
- **Overlays, Shimmers, Adaptive Transitions & Form UX (`lib/core/widgets/`, `lib/navigation/`):** Added `AppBottomSheet`, `AppSelectionBottomSheet`, `AppDialog`, `AppSnackBar`, `AppShimmer`, `AppAdaptiveText`, `AppAdaptiveButtonRow`, `FormErrorScrollHelper`, `AppAnimatedChevron`, and `AppPageTransitions.adaptive`.
- **Expanded Custom Lints (`packages/app_lints`):** Expanded from 11 to **18 rules** (14 `ERROR`, 4 `WARNING`), promoting `avoid_single_child_scroll_view_column` to `ERROR` and adding `avoid_nested_scroll_column_or_width_wrapper`, `avoid_raw_logging_calls`, `avoid_raw_modals_and_snackbars`, `log_fields_convertible`, `avoid_unsafe_emit_after_await`, `text_field_input_action`, and `numeric_input_validation` (27 lint unit tests).
- **Tooling, Deps & Android Security Defaults (`ADR-0005`):** Added `tool/{check_deps.sh,run.sh,sync_widget_preview_overrides.sh}`, set `minSdk >= 24`, `android:allowBackup="false"`, and `android:enableOnBackInvokedCallback="true"`, synced `pubspec.yaml` & `packages/app_lints/pubspec.yaml` latest bounds, added `docs/contracts/api_endpoint_registry.md` template, updated ADRs, engineering guides, `AGENTS.md`, and `.agent/skills/*`.

## [1.0.1] - 2026-12-15

### Security & Tooling
- **Gradle 9.9.4-all (`GHSA-586q-8676-p43g`):** Upgraded Android Gradle wrapper to `9.9.4-all` with SHA-256 verification and updated Android Gradle Plugin to `9.5.3` with `android.newDsl=true` and `android.builtInKotlin=true` (matching `pesantrenqu-mpos-mobile-v2`).
- **Template Sync & Dependencies:** Synced dependency constraints and lockfiles to latest compatible releases (`material_ui` `^1.14.0`, `go_router` `^18.2.1`, `flutter_svg` `^2.6.0`, `bloc` `^9.2.3`, `flutter_bloc` `^9.1.3`, `bloc_test` `^10.0.2`, `build_runner` `^2.17.1`, `flutter_gen_runner` `^5.15.1`), updated documentation website, and bumped package version to `1.0.1+1`.

## [1.0.0] - 2026-12-14

### Added
- Initial `flutter-blueprint` template baseline extracted and generalized from `pesantrenqu-mpos-mobile-v2`.
- Multi-flavor (`dev`, `staging`, `prod`) Android/iOS setup, `.config/*.example.json`, `init.zsh`, `tool/{setup_env,run}.sh`, VS Code & Android Studio run configurations, and GitHub Actions CI.
- `packages/app_lints` (`analysis_server_plugin`) with 11 architecture, M3 token, l10n, routing, motion, and scroll lint rules + unit test suite.
- Pure 3-layer Clean Architecture core (`config`, `di`, `error`, `network`, `storage`, `services`, `extensions`, `utils`, `theme`, `widgets`) with neutral Material 3 Light/Dark palette, `AppMotion`, `gen-l10n` (`en`/`id`), and `@AppPreview` support.
- Adaptive 3-tab `MainShellPage` (`HomePage` layout & component showcase, `ExamplePage` Clean Architecture demo, `SettingsPage` theme/locale switcher) with `AppBottomNavigationBar` and `AppNavigationRail`.
- Full unit, widget, accessibility (`expectAccessibilityGuidelines`), and boot integration tests.
- Complete engineering docs, ADRs (`0001`, `0002`), operations guides (`new-project-checklist.md`, `template-sync.md`), and `.agent/skills/` (`clean-arch-feature`, `conventional-commit`, `figma-slicing`, `flutter-docs-lookup`, `pubspec-upgrade`, `template-sync`).
