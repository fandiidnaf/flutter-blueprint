# Platforms, Gradle / SPM & Dependency Tooling Guide

Standards for keeping Android, iOS, dependencies, and Flutter IDE Widget Previews clean and up to date.

> **Decision Reference**: See [`ADR-0005`](../../ADR/0005-android-built-in-kotlin-ios-spm-and-tooling.md).

---

## 1. Android Build Standards (`newDsl`, `builtInKotlin` & Security)

- **AGP 9+ Built-in Kotlin & New DSL**: Android configuration assumes `android.newDsl=true` and `android.builtInKotlin=true` in `android/gradle.properties` (without legacy `org.jetbrains.kotlin.android` plugin wiring in root `build.gradle.kts`).
- **Minimum SDK & Manifest Security Defaults**:
  - `android/app/build.gradle.kts` sets `minSdk = maxOf(flutter.minSdkVersion, 24)` (`Android 7.0+`).
  - `android/app/src/main/AndroidManifest.xml` enables:
    - `android:allowBackup="false"` (prevents encrypted tokens / secure storage artifacts from being backed up to Google Drive / ADB).
    - `android:enableOnBackInvokedCallback="true"` (supports native Predictive Back animations on Android 13+).

---

## 2. iOS Swift Package Manager (SPM) Standard

- Prefer Flutter Swift Package Manager compatibility (`enable-swift-package-manager`) for new plugins whenever supported upstream.
- Always check both CocoaPods and SPM installation notes in `pub.dev` official documentation when adding native plugins (`permission_handler`, `geolocator`, `camera`, `flutter_secure_storage`, etc.) and document required `ios/Runner/Info.plist` usage descriptions in the owning `lib/core/services/<service>/README.md`.
- For custom native Kotlin/Swift bridges using `jnigen` and `ffigen`, see **[Native Interop Guide](native-interop.md)**.

---

## 3. Dependency Hygiene (`tool/check_deps.sh`)

Run `sh tool/check_deps.sh` (from repo root, via `fvm` or explicit `FLUTTER_CMD` / `DART_CMD`) after every `pubspec.yaml` or `packages/app_lints/pubspec.yaml` edit:

1. Rejects any `any` version constraint.
2. Verifies every `^X.Y.Z` lower bound in root `pubspec.yaml` and `packages/app_lints/pubspec.yaml` matches `pubspec.lock`.
3. Blocks unapproved `dependency_overrides` outside `APPROVED_OVERRIDES` in `tool/check_deps.sh`.
4. Checks whether any approved temporary fork has a newer clean release on `pub.dev` so stale overrides can be retired.

---

## 4. Temporary Vendored Fork & `.widget_preview` Sync Policy

If a downstream project built from `flutter-blueprint` must temporarily fork a plugin under `packages/<pkg>/` (because `pub.dev` latest blocks `builtInKotlin` or iOS SPM):

1. Include `packages/<pkg>/FORK_NOTICE.md` linking the upstream issue/PR.
2. Register the override in `tool/check_deps.sh` (`APPROVED_OVERRIDES`).
3. Run `sh tool/sync_widget_preview_overrides.sh` whenever `.widget_preview/` is regenerated (since Flutter's `PreviewPubspecBuilder` does not copy root `dependency_overrides` automatically).
4. Delete the fork and `dependency_overrides` entry as soon as upstream ships a fix on `pub.dev`.
