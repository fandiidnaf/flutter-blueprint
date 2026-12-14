---
name: pubspec-upgrade
description: Audit pubspec.yaml for outdated dependencies, research changelogs and breaking changes online, propose a safe upgrade plan, apply upgrades, fix breakages, and verify with analyze and tests.
---

# Pubspec Outdated Checker & Safe Upgrader

Use this skill when the user asks to check, audit, or upgrade packages in `pubspec.yaml` (or `packages/app_lints/pubspec.yaml`).

## Workflow

### 1. Inspect Current & Outdated Versions
Run inside the project root:
```bash
fvm flutter pub outdated
```
Separate findings into:
- **Patch / Minor updates** (compatible under current constraints)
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
1. Update version constraints in `pubspec.yaml` (avoid blind `any` or unnecessary `dependency_overrides`).
2. Run `fvm flutter pub get`.
3. Regenerate assets/l10n if relevant (`fvm flutter gen-l10n` and `fvm dart run build_runner build --delete-conflicting-outputs`).
4. Fix all analyzer/compiler breakages and deprecated API calls in `lib/` and `test/`.

### 5. Mandatory Verification
Run and confirm all pass with zero errors:
```bash
fvm flutter analyze
fvm flutter test
cd packages/app_lints && fvm dart analyze && fvm dart test
```
Do not auto-commit—report the exact summary so the user can review and approve committing (e.g., `chore(deps): upgrade <package> to <version>`).
