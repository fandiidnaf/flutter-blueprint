# ADR-0001: Base Architecture, Core Stack, M3 Design System, and Tooling

- **Status**: Accepted
- **Date**: 2026-12-14

## Context

New cross-platform Flutter applications require an explicit, low-boilerplate architecture that scales across teams and works cleanly with AI coding agents without introducing speculative abstractions or heavy codegen friction.

## Decisions

1. **Lean 3-Layer Clean Architecture**:
   - Features follow `domain` / `data` / `presentation` (+ `di`).
   - `usecase/` is **optional** (created only when business validation or multi-step orchestration exists; simple CRUD calls `Repository` directly from `Bloc`/`Cubit`).
   - `DataSource` throws typed `NetworkException` / cache exceptions; `RepositoryImpl` catches and maps to `Either<AppFailure, T>` via `dart_either`.
2. **Core Stack & Codegen Restraint**:
   - State: `flutter_bloc` + `bloc`; DI: `get_it`; Routing: `go_router`; HTTP: `dio`; FP: `dart_either`; Equality: `equatable`.
   - Avoid `freezed`, `json_serializable`, `injectable`, and `auto_route`. `build_runner` is restricted to `flutter_gen_runner` for assets and fonts.
3. **Pure Material 3 Design System & Built-in `gen-l10n`**:
   - Use Flutter's `material_ui` (`ColorScheme` light/dark templates, `TextTheme` roles) with standard `Text(...)` widgets (no `AppText` wrapper) and concise `BuildContext` / `TextStyle` extensions.
   - Adopt official M3 Spacing (`AppSpacing`, 8dp scale) and M3 Shape (`AppRadius`) tokens.
   - Use `flutter_localizations` + `gen-l10n` (`lib/l10n/gen/`, `app_en.arb` template + `app_id.arb`) with `LocaleCubit` and `ThemeModeCubit`.
4. **3 Environments / Flavors**:
   - `main_dev.dart`, `main_staging.dart`, `main_prod.dart` paired with `--dart-define-from-file=.config/<env>.json` and `.dev`/`.staging` appId suffixes.
5. **Custom Lint Engine (`packages/app_lints`)**:
   - Build a local Dart `analysis_server_plugin` (for Dart `3.14.0` analyzer compatibility) to enforce Clean Architecture boundaries, M3 design tokens, localized strings, typed routing, and scroll hygiene.
6. **Platform Abstractions & Native Interop**:
   - Abstract vendor/platform services behind `I*Service` interfaces under `lib/core/services/<service>/`.
   - Prefer Flutter built-in / pub packages first; use `jnigen` / `ffigen` over `MethodChannel` when custom native bridges are needed.
7. **Testing & E2E Strategy**:
   - Mirror `lib/` under `test/` for unit and widget tests (`flutter_test`, `bloc_test`, `mocktail`, `expectAccessibilityGuidelines`), `integration_test/` for E2E journeys, and `packages/app_lints/test/` for lint rules.

## Consequences

- **Positive**: Fast onboarding, zero `freezed` build-time drag, full Dart 3.14 analyzer compatibility, and strict static guardrails.
- **Trade-offs**: Manual `fromJson`/`toJson`/`copyWith`/`props` requires disciplined unit tests on models and entities.
