# Flutter Blueprint (`flutter_blueprint`)

Production-ready, AI-assisted Flutter template implementing a **Lean 3-Layer Clean Architecture**, **Material Design 3** native tokens, custom Dart `analysis_server_plugin` guardrails (`packages/app_lints`), built-in `gen-l10n` (`en`/`id`), adaptive shell navigation (`GoRouter`), and multi-environment flavors (`dev`, `staging`, `prod`).

---

## Highlights

- **Lean 3-Layer Clean Architecture**: Feature vertical slices (`domain/`, `data/`, `presentation/`, `di/`) with optional UseCases, `Equatable` entities, strict `JsonParser` DTOs, `dart_either` `Either<AppFailure, T>`, and `GetIt` composition roots.
- **Material 3 Native Design System**: Light + Dark `ColorScheme`, `AppExtendedColors`, `AppSpacing` (8dp grid), `AppRadius`, `AppMotion` (reduced-motion aware), `AppBreakpoints`, and `PlusJakartaSans` typography—with zero `AppText` wrappers.
- **Custom Static Guardrails (`packages/app_lints`)**: 20 native `analysis_server_plugin` rules (15 `ERROR`, 5 `WARNING`) enforcing layer boundaries, M3 design tokens, localized strings, typed routing, logging/redaction, modal/snackbar centralization, `ApiEnvelope` unwrapping, pagination helpers, form input safety, async Cubit safety, and scroll performance.
- **Structured Observability & Modular Networking**: `AppLogger`, `ILogBuffer` / `InMemoryLogBuffer` ring buffer with `LogRedactor`, `AppBlocObserver`, `AppRouteObserver`, `AppUserActionTracker`, and split Dio interceptors (`NetworkLoggingInterceptor` with cURL & cleaned stack traces).
- **Reusable Core UI & Overlays**: `AppButton`, `AppAdaptiveButtonRow`, `AppTextFormField`, `FormErrorScrollHelper`, `AppBottomSheet`, `AppSelectionBottomSheet` (shimmer/retry/refresh), `AppDialog`, `AppExitConfirmationDialog`, `AppLoadingDialog` + `AppStaggeredDotsWave`, `AppVersionFooter`, `AppToast` (`toastification`), `AppShimmer`, `AppErrorView`, `AppEmptyView`, `AppOverflowTooltip`, `QuantityStepper`, `SegmentedTabSwitch`, `AppHeaderBackground`, `AppStickyActionBottomBar`, `ResponsiveBuilder`, and `AppAnimated*` primitives (`SafeEmitMixin` for async Cubits, `PrefsStorage` for theme/locale persistence).
- **AI-Native Engineering**: Includes [AGENTS.md](AGENTS.md), engineering docs, ADRs, and reusable `.agent/skills/` workflows.

---

## Prerequisites

- **FVM** with Flutter `3.50.1` / Dart `3.14.0` (pinned in [`.fvmrc`](.fvmrc)):
  ```bash
  fvm install
  ```
- **Xcode** (for iOS) and **Android SDK** (for Android)

---

## Quick Start

Run the bootstrap script (generates `.config/*.json` from `*.example.json`, installs root + `packages/app_lints` dependencies, and generates `lib/l10n/gen/`):

```bash
./init.zsh
```

Or run the steps manually:

```bash
./tool/setup_env.sh
fvm flutter pub get
fvm flutter pub get -C packages/app_lints
fvm flutter gen-l10n
```

---

## Running the App

| Flavor | Entrypoint | Android Application ID | iOS Bundle ID |
| --- | --- | --- | --- |
| `dev` | `lib/main_dev.dart` | `dev.blueprint.app.flutter_blueprint.dev` | `dev.blueprint.app.flutterBlueprint.dev` |
| `staging` | `lib/main_staging.dart` | `dev.blueprint.app.flutter_blueprint.staging` | `dev.blueprint.app.flutterBlueprint.staging` |
| `prod` | `lib/main_prod.dart` | `dev.blueprint.app.flutter_blueprint` | `dev.blueprint.app.flutterBlueprint` |

```bash
./tool/run.sh dev
./tool/run.sh staging
./tool/run.sh prod --release
```

*(VS Code `.vscode/launch.json` and Android Studio `.idea/runConfigurations/` are also preconfigured.)*

---

## Verification & Codegen

```bash
# Static analysis (including packages/app_lints)
fvm flutter analyze

# Root unit & widget tests
fvm flutter test

# Custom lint plugin tests
cd packages/app_lints && fvm dart analyze && fvm dart test

# Dependency bounds & override hygiene check
sh tool/check_deps.sh

# E2E integration tests (requires connected emulator/device)
fvm flutter test integration_test/ -t lib/main_dev.dart --flavor dev --dart-define-from-file=.config/dev.json

# Regenerate l10n & assets
fvm flutter gen-l10n
fvm dart run build_runner build --delete-conflicting-outputs
```

### Team Loop Engineering Setup

Automated verification lives in `scripts/loop/verify.sh` (`fast`, `commit`, `full`, `status`) and is shared across local Git hooks, AI harness hooks (`.agents/hooks.json`, `.claude/settings.json`), and GitHub Actions CI.

```bash
# Enable local pre-commit / pre-push hooks once per clone
git config core.hooksPath .githooks

# Manual checks
bash scripts/loop/verify.sh status
bash scripts/loop/verify.sh fast
bash scripts/loop/verify.sh full
```

- **Windows**: Hooks require `bash` + `python3` (use **Git Bash** or **WSL**).
- **Separated override flags**:
  - `LOOP_SKIP=1` — emergency hook bypass (prints notice; CI still verifies)
  - `LOOP_ALLOW_SUPPRESS=1` — allow newly added lint suppressions only
  - `LOOP_ALLOW_TEST_REMOVAL=1` — allow skipped tests / net deleted assertions only
  - `LOOP_ALLOW_SECRET_FP=1` — last-resort override for verified false-positive secret findings only (never bypassed by the flags above; prefer `.gitleaksignore`)
  - `LOOP_VERBOSE=1` / `LOOP_TIMING=1` / `LOOP_CHECK_DEPS=1` / `LOOP_CHECK_FORMAT=1`
- **Legacy format drift**: `fast` auto-formats new/clean files while skipping pre-existing unformatted files to keep diffs small. After a standalone reformat PR (`fvm dart format lib test packages/app_lints`), record its SHA in `.git-blame-ignore-revs` and enable `LOOP_CHECK_FORMAT=1` in CI.
- **Personal AI harness overrides**: keep local overrides in `.claude/settings.local.json` (git-ignored) instead of editing shared team configs like `.claude/settings.json`.

---

## Widget Previews

Annotate preview functions in `lib/` with `@AppPreview(...)` from `package:flutter_blueprint/core/widgets/widget_preview.dart`:

```bash
fvm flutter widget-preview start
```

`.widget_preview/` is auto-generated per machine and remains git-ignored.

---

## Documentation & Guides

- [AGENTS.md](AGENTS.md) — Operating contract & non-negotiable guardrails for engineers and AI agents
- [docs/README.md](docs/README.md) — Documentation index
- [docs/engineering/architecture.md](docs/engineering/architecture.md) — Lean 3-Layer Clean Architecture & multi-host networking
- [docs/engineering/design-system.md](docs/engineering/design-system.md) — Material 3 tokens, accessibility, motion & `l10n`
- [docs/engineering/rules.md](docs/engineering/rules.md) — Coding conventions, 20 `app_lints` rules & modularization
- [docs/engineering/logging.md](docs/engineering/logging.md) — Structured observability, redaction & `ILogBuffer` guide
- [docs/engineering/platforms.md](docs/engineering/platforms.md) — Android `newDsl`/`builtInKotlin` + security, iOS SPM & `tool/check_deps.sh`
- [docs/engineering/native-interop.md](docs/engineering/native-interop.md) — Opt-in `jnigen` (Kotlin) & `ffigen` (Swift) native bridge guide
- [docs/engineering/rbac.md](docs/engineering/rbac.md) — Opt-in declarative RBAC architecture guide
- [docs/engineering/testing.md](docs/engineering/testing.md) — Unit, Widget, accessibility & E2E standards
- [docs/contracts/api_endpoint_registry.md](docs/contracts/api_endpoint_registry.md) — Code-verified API endpoint registry template
- [docs/operations/new-project-checklist.md](docs/operations/new-project-checklist.md) — Starting a new project from this template
- [docs/operations/template-sync.md](docs/operations/template-sync.md) — Porting improvements back from active apps
- [ADR/README.md](ADR/README.md) — Architectural Decision Records
- [CHANGELOG.md](CHANGELOG.md) — Template version & sync log
