---
name: flutter-docs-lookup
description: Always verify latest official Flutter, Dart, Material 3, and package documentation from the internet before implementing or recommending APIs.
---

# Latest Official Documentation Lookup

Flutter (`3.50.1`), Dart (`3.14.0`), `material_ui`, and core packages evolve rapidly. Never rely on stale memory for API signatures or deprecations.

## When to Use

- Before implementing new framework features (`material_ui`, `gen-l10n`, `go_router`, `flutter_bloc`, `dart_either`, `flutter_gen_runner`).
- Before designing `jnigen` / `ffigen` native bridges or `analysis_server_plugin` rules.
- When resolving deprecation warnings or analyzer errors after SDK/package updates.

## Workflow

1. **Check local SDK & package versions first**:
   - Inspect `.fvmrc` and `pubspec.yaml` / `pubspec.lock`.
   - For already-installed packages (such as `material_ui` or `go_router`), inspect the exact API in `~/.pub-cache/hosted/pub.dev/`.
2. **Search authoritative online sources**:
   - Flutter & i18n docs: `https://docs.flutter.dev` (e.g., `docs.flutter.dev/ui/internationalization`)
   - Material 3 specs & tokens: `https://m3.material.io`
   - Dart language & interop (`jnigen`/`ffigen`): `https://dart.dev`
   - Package changelogs & API docs: `https://pub.dev/packages/<package>`
3. **Align with project rules**:
   - Cross-check any official example against `docs/engineering/architecture.md` and `docs/engineering/design-system.md` (e.g., no `freezed`, no custom `AppText`, use `dart_either` instead of `fpdart`).
4. **Record material decisions**:
   - If a new official pattern changes project conventions, document it in `docs/engineering/` or add an ADR under `ADR/`.
