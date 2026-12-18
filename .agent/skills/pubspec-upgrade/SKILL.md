---
name: pubspec-upgrade
description: Enforce strict latest-package policy when adding dependencies, audit pubspec.yaml and packages/app_lints for outdated dependencies, research changelogs online, apply upgrades, and verify with check_deps.sh, analyze, and tests.
---

# Pubspec Latest Enforcer & Safe Upgrader

Use this skill whenever adding a new package/plugin OR checking, auditing, or upgrading dependencies in `pubspec.yaml` and `packages/app_lints/pubspec.yaml`.

## Adding a New Package (Strict Latest Rule)

1. **Always resolve from `pub.dev` latest**:
   - Prefer `fvm flutter pub add <package>` (or `cd packages/app_lints && fvm dart pub add <package>`) rather than typing version constraints by hand.
   - If editing `pubspec.yaml` manually, verify the latest stable version on `https://pub.dev/packages/<package>` first and write the exact `^<latest>` caret floor.
2. **Check official latest setup docs & native compliance (`pub.dev` README)**:
   - Verify and apply all required Android (`AndroidManifest.xml`, `build.gradle.kts` `minSdk`/`compileSdk`, `allowBackup`), iOS (`Info.plist`, `AppDelegate.swift`, Swift Package Manager), and Dart lifecycle requirements.
3. **Verify compatibility**:
   - Check SDK constraint compatibility with `.fvmrc` (`Flutter 3.50.1` / `Dart 3.14.0`).

## Upgrade Workflow

### 1. Inspect Current & Outdated Versions
Run inside the project root and `packages/app_lints`:
```bash
fvm flutter pub outdated
(cd packages/app_lints && fvm dart pub outdated)
sh tool/check_deps.sh
```
Separate findings into:
- **Patch / Minor / Stale Floor updates** (sync `^X.Y.Z` caret floors to match `pubspec.lock` / `pub.dev` latest)
- **Major / Breaking updates** (new major version in `Resolvable` or `Latest`)

### 2. Check Changelogs & Breaking Changes Online
For every package with a **major** update (or risky minor update like `go_router`, `flutter_bloc`, `dio`, `material_ui`, `build_runner`, `analyzer`):
- Look up `https://pub.dev/packages/<package>/changelog` and migration guides.
- Check SDK constraint compatibility with `.fvmrc` (`Flutter 3.50.1` / `Dart 3.14.0`).
- Check Android AGP and iOS deployment target compatibility for native plugins.

### 3. Present Impact Report Before Major Upgrades
Before editing `pubspec.yaml` for major upgrades, summarize for the user:
- Current vs Latest version
- Key breaking changes and affected files in `lib/` or `test/`
- Any blocked packages (and why)

### 4. Apply Upgrade & Handle Breakages
1. Update version constraints in `pubspec.yaml` / `packages/app_lints/pubspec.yaml` so every `^X.Y.Z` lower bound matches the latest resolved version (never use `any` or unapproved `dependency_overrides`; if `.widget_preview/` exists alongside `dependency_overrides`, run `sh tool/sync_widget_preview_overrides.sh`).
2. Run:
   ```bash
   fvm flutter pub upgrade
   fvm flutter pub get
   (cd packages/app_lints && fvm dart pub upgrade)
   ```
3. Regenerate assets/l10n if relevant (`fvm flutter gen-l10n` and `fvm dart run build_runner build --delete-conflicting-outputs`).
4. Fix all analyzer/compiler breakages and deprecated API calls in `lib/`, `packages/app_lints/`, and `test/`.

### 5. Mandatory Verification
Run and confirm all pass with zero errors:
```bash
sh tool/sync_widget_preview_overrides.sh
sh tool/check_deps.sh
fvm flutter analyze
fvm flutter test
cd packages/app_lints && fvm dart analyze && fvm dart test
```
Do not auto-commit—report the exact summary so the user can review and approve committing (e.g., `chore(deps): upgrade <package> to <version>`).
