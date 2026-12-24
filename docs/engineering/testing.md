# Testing & E2E Strategy

Every layer, feature, custom lint, and native bridge in `flutter-blueprint` is backed by fast, deterministic tests.

---

## 1. Test Pyramid & Directory Layout

```text
test/                                   # Mirrors lib/ 1:1 (Unit & Widget tests)
├─ helpers/pump_app.dart                # Shared M3 + l10n + expectAccessibilityGuidelines
├─ di/injection_test.dart               # GetIt wiring smoke test
├─ core/                                # config, error, network, theme, utils, widgets
├─ navigation/                          # AppRouter unique routes & MainShellPage responsive tests
└─ features/                            # Unit (entity/data/cubit) + Page widget tests

integration_test/
└─ app_boot_test.dart                   # Boot, navigation, theme & locale E2E smoke test

packages/app_lints/test/                # Positive & negative AST tests for all 18 lint rules
```

---

## 2. Layer Expectations

| Test Type | Tooling | Required For |
| --- | --- | --- |
| **Unit Tests** | `flutter_test`, `mocktail`, `bloc_test` | Entities, UseCases, DTO `fromJson`/`toEntity`, DataSources, `RepositoryImpl`, Blocs/Cubits, `core/` utilities |
| **Widget Tests** | `flutter_test` (`WidgetTester`) | Pages (`BlocBuilder` + `BlocListener`), reusable `core/widgets/`, adaptive shell, Light/Dark & `en`/`id` rendering |
| **Accessibility Gates** | `expectAccessibilityGuidelines` | Interactive pages, navigation chrome, and shared `core/widgets/` (`checkTapTarget: false` allowed for compact controls) |
| **E2E Tests** | Flutter `integration_test` | Critical user journeys per feature |
| **Lint Tests** | `analyzer_testing` + `test` | Every `analysis_server_plugin` rule in `packages/app_lints` |

---

## 3. Key Testing Rules

1. **Offline & Deterministic**: Never make live HTTP calls in `test/`; mock `Dio` / `DataSource` / `Repository` via `mocktail` or fake adapters.
2. **Vertical `HUG` Assertions on `SliverFillRemaining` Cards**: For vertically centered screens using `CustomScrollView` + `SliverFillRemaining(hasScrollBody: false)`, assert both vertical centering and compact card height so a missing `mainAxisSize: MainAxisSize.min` inside a cross-file card widget cannot slip through.
3. **Accessibility Checks**: Run `await expectAccessibilityGuidelines(tester)` in widget tests for interactive pages, shell chrome, and shared `core/widgets/`.

---

## 4. Verification Commands

```bash
# Unit & Widget tests
fvm flutter test

# Custom lint package tests
cd packages/app_lints && fvm dart analyze && fvm dart test

# Check pubspec bounds, lockfiles, and dependency_overrides
sh tool/check_deps.sh

# E2E integration tests (on connected Android/iOS emulator or device)
fvm flutter test integration_test/ -t lib/main_dev.dart --flavor dev --dart-define-from-file=.config/dev.json

# Native Android unit tests & Android Lint (built-in AGP; no extra CLI install required)
cd android && ./gradlew :app:testProdDebugUnitTest :app:lintProdDebug --console=plain

# Native iOS Swift Testing unit tests (RunnerTests)
xcodebuild test -workspace ios/Runner.xcworkspace -scheme prod -destination 'platform=iOS Simulator,name=iPhone 16'
```

*Note*: `ktlint` and `swiftlint` are optional local style linters and are not required for teammates or builds.
