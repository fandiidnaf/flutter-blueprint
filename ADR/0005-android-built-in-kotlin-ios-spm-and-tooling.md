# ADR-0005: Android Modern Gradle (`newDsl` / `builtInKotlin`), iOS SPM & Dependency Hygiene

- **Status**: Accepted
- **Date**: 2026-12-18

## Context

Flutter `3.50.1` / Dart `3.14.0` adopts modern Android and iOS build defaults:

1. **Android**: AGP 9+ with `android.newDsl=true` and `android.builtInKotlin=true`, removing legacy root `kotlin-gradle-plugin` script plugins in favor of AGP's built-in Kotlin toolchain, plus stricter security defaults (`minSdk >= 24`, `android:allowBackup="false"`, Predictive Back `android:enableOnBackInvokedCallback="true"`).
2. **iOS**: Swift Package Manager (`enable-swift-package-manager: true` in `.vscode` / Flutter config / `ios/Runner.xcodeproj`) instead of relying solely on legacy CocoaPods setup assumptions.
3. **Dependency Drift & Ephemeral `.widget_preview` Sync**: Downstream apps sometimes fall behind `pub.dev` latest or temporarily fork an upstream plugin that blocks `builtInKotlin`/`SPM`. Without automated checks, deprecated `dependency_overrides`, floor/lockfile drift, or stale `.widget_preview/pubspec.yaml` overrides break CI and developer IDE previews.

## Decisions

1. **Modern Android & iOS Defaults**:
   - Configure Android with `minSdk = maxOf(flutter.minSdkVersion, 24)`, `android:allowBackup="false"` (protecting encrypted storage / tokens from cloud backup extraction), and `android:enableOnBackInvokedCallback="true"` for native Predictive Back gestures.
   - Keep `gradle.properties` compatible with AGP's `android.newDsl=true` and `android.builtInKotlin=true`.
   - Support iOS Swift Package Manager cleanly alongside CocoaPods compatibility when plugins transition.
2. **Strict Latest Policy & Automated Verification (`tool/check_deps.sh`)**:
   - All packages in root `pubspec.yaml` and `packages/app_lints/pubspec.yaml` must track compatible latest releases on `pub.dev` without `any` bounds.
   - `tool/check_deps.sh` enforces:
     - Zero `any` version constraints.
     - Caret lower bounds (`^X.Y.Z`) match resolved versions in `pubspec.lock`.
     - Zero unapproved `dependency_overrides` outside an explicit `APPROVED_OVERRIDES` allowlist (empty by default in `flutter-blueprint`).
     - Alerts when any temporarily vendored override has a clean newer upstream release on `pub.dev`.
3. **Temporary Vendored Fork Policy (`packages/<pkg>/`)**:
   - Prefer keeping `dependency_overrides` empty in `flutter-blueprint`.
   - If a downstream project must temporarily fork a plugin to unblock `builtInKotlin` or iOS SPM, place it in `packages/<pkg>/` with `FORK_NOTICE.md`, register it in `tool/check_deps.sh` `APPROVED_OVERRIDES`, sync `.widget_preview/pubspec.yaml` via `tool/sync_widget_preview_overrides.sh`, and delete the fork once upstream catches up.

## Consequences

- **Positive**: Fast, future-proof Android/iOS builds, hardened default Android manifest/SDK baseline, zero accidental unpinned overrides, and automated guardrails in CI (`tool/check_deps.sh`).
- **Trade-offs**: Teams must re-run `flutter pub upgrade` / keep `^X.Y.Z` floors aligned with `pubspec.lock` whenever dependencies update so `tool/check_deps.sh` exits `0`.

## Downstream Resolution Note (2026-12-29)

- Upstream `flutter_image_compress_common 1.2.0` (pulled by `flutter_image_compress ^2.5.2`) resolved the false KGP warning under Android Built-in Kotlin (`#422`), decoded wide-gamut sources into sRGB (`#411`), and updated Darwin SwiftPM support (`#409`, `#419`).
- Downstream apps carrying a temporary `flutter_image_compress_common` vendored fork can safely remove the fork folder and `dependency_overrides:` entry while retaining `tool/sync_widget_preview_overrides.sh` and the `APPROVED_OVERRIDES` governance gate for any future ADR-approved override.
