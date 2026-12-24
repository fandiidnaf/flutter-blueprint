---
name: flutter-docs-lookup
description: Always verify latest official Flutter, Dart, Material 3, and package documentation from the internet before implementing or recommending APIs.
---

# Latest Official Documentation Lookup

Flutter (`3.50.1`), Dart (`3.14.0`), `material_ui`, and core packages evolve rapidly. Never rely on stale memory for API signatures or deprecations.

## When to Use

- Before adding, configuring, or upgrading **any** `pubspec.yaml` plugin or package (check both Dart APIs and native Android/iOS setup).
- Before implementing new framework features (`material_ui`, `gen-l10n`, `go_router`, `flutter_bloc`, `dart_either`, `flutter_gen_runner`).
- Before designing `jnigen` / `ffigen` native bridges or `analysis_server_plugin` rules.
- When resolving deprecation warnings or analyzer errors after SDK/package updates.

## Workflow

1. **Verify live official web docs AND local SDK/package versions (Mandatory — never rely on memory)**:
   - Inspect `.fvmrc` and `pubspec.yaml` / `pubspec.lock`.
   - Always search **live official web docs across the full web** — do **not** stop at `pub.dev` or `docs.flutter.dev`. Follow each package's linked documentation site, official GitHub repo/releases/issues, and platform/vendor docs (`firebase.google.com/docs`, `developer.apple.com`, `developer.android.com`, `dart.dev`, etc.), always targeting the **latest** stable release.
   - Cross-check against the installed package's `README.md`, `CHANGELOG.md`, `example/`, and native Android/iOS source in `~/.pub-cache/hosted/pub.dev/<pkg>-<version>/` before adding, configuring, or removing native plugin hooks (especially `UIScene` + SPM bridging headers and delegate sharing).
2. **Search authoritative online sources**:
   - Flutter & i18n docs: `https://docs.flutter.dev` (e.g., `docs.flutter.dev/ui/internationalization`)
   - Material 3 specs & tokens: `https://m3.material.io`
   - Dart language & interop (`jnigen`/`ffigen`): `https://dart.dev`
   - Package setup, changelogs & API docs: `https://pub.dev/packages/<package>`
3. **Verify Native Platform & Lifecycle Requirements (Mandatory for Plugins)**:
   - **Android**: Check `AndroidManifest.xml` (`allowBackup`, permissions, manifest placeholders) and `android/app/build.gradle.kts` (`minSdk`, `compileSdk`).
   - **iOS (Swift Package Manager)**: Check `ios/Runner/Info.plist`, `ios/Runner/AppDelegate.swift`, `IPHONEOS_DEPLOYMENT_TARGET`, and any SPM environment variables (never apply stale CocoaPods `Podfile` instructions unless a `Podfile` actually exists).
   - **Dart Runtime Lifecycle**: Check required `AppLifecycleState` (`WidgetsBindingObserver`), init/dispose contracts, and major-version parameter removals.
4. **Align with project rules**:
   - Cross-check any official example against `docs/engineering/architecture.md`, `docs/engineering/design-system.md`, and `docs/engineering/rules.md` (e.g., no `freezed`, no custom `AppText`, use `dart_either` instead of `fpdart`).
5. **Record material decisions**:
   - Keep `lib/core/services/<service>/README.md` or `lib/core/storage/README.md` updated with verified setup steps; if a new official pattern changes project conventions, document it in `docs/engineering/` or add an ADR under `ADR/`.
