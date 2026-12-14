---
name: template-sync
description: Safely port generalizable core, widget, lint, navigation, doc, and skill updates from downstream apps (e.g., pesantrenqu-mpos-mobile-v2) back into flutter-blueprint without leaking domain logic or branding.
---

# Sync General Updates Into `flutter-blueprint`

Use this skill whenever the user wants to update `flutter-blueprint` with improvements made in an active downstream app (such as `pesantrenqu-mpos-mobile-v2`).

## 1. Resolve Reference Path (Read-Only)

- Check `.config/local_refs.env` (`UPSTREAM_REFERENCE_DIR=...`) or default sibling path (e.g., `../../siesta/pesantrenqu-mpos-mobile-v2`).
- **Strictly read-only**: Never modify, format, or commit inside the downstream app repository.

## 2. Classify Changes (General vs Domain-Specific)

Inspect recent commits (`git log --oneline -n 20`) or specific files in the reference repo:

- **Sync into `flutter-blueprint`**:
  - `lib/core/{config,di,error,extensions,network,storage,theme,utils}/` bug fixes, performance improvements, or helper additions
  - Reusable UI primitives and motion wrappers in `lib/core/widgets/`
  - New rules, fixes, or test cases in `packages/*_lints/` -> `packages/app_lints/`
  - Adaptive shell, route helper, or transition upgrades in `lib/navigation/{config,shell}/`
  - Engineering docs, ADR patterns, `.agent/skills/`, and CI improvements
- **Skip / Keep Out of Template**:
  - Business features (`cashier`, `reports`, checkout, tenant-specific flows)
  - Domain-specific widgets (`*WalletCard`, `*CheckoutButton`, etc.)
  - Client branding, production/staging URLs, proprietary icons/illustrations

## 3. Generalize & Port Cleanly

1. **Rename symbols & packages**:
   - `package:<source_pkg>/` -> `package:flutter_blueprint/`
   - Domain prefixes (e.g., `Pos*`, `pos_lints`) -> `App*`, `app_lints`
   - Keep `AppTheme` neutral and `ApiHost` generic (`main`, `auth`, `assets`)
2. **Preserve modularization & `l10n`**:
   - Move any new user-facing copy into `lib/l10n/app_en.arb` and `lib/l10n/app_id.arb` and run `fvm flutter gen-l10n`.
   - Update affected folder `README.md`, `docs/engineering/*`, or `ADR/*`.
3. **Sync tests 1:1**:
   - Port/adapt unit, widget, lint, and `expectAccessibilityGuidelines` tests under `test/` or `packages/app_lints/test/`.
4. **Update `CHANGELOG.md`**:
   - Add an entry summarizing what was synced and from which source commit/date.

## 4. Verification Gate

Run and verify zero errors/failures before presenting changes (or committing per section if requested):

```bash
cd packages/app_lints && fvm dart analyze && fvm dart test
cd ../..
fvm flutter gen-l10n
fvm flutter analyze
fvm flutter test
```
