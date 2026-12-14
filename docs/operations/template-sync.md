# Template Sync Guide (Downstream App -> `flutter-blueprint`)

Whenever an active downstream application (such as `pesantrenqu-mpos-mobile-v2`) improves core infrastructure, widgets, lints, docs, or AI skills, port generalizable improvements back into `flutter-blueprint` cleanly.

> AI agents can execute this workflow using `.agent/skills/template-sync/SKILL.md`.

## 1. Eligibility Filter (What Belongs in the Template)

**Port to `flutter-blueprint`:**
- `lib/core/{config,di,error,extensions,network,storage,theme,utils}/` improvements
- Truly reusable `lib/core/widgets/` primitives and motion wrappers
- `packages/app_lints/` new rules, bug fixes, or AST edge-case improvements
- `lib/navigation/{config,shell}/` responsive/accessibility/transition upgrades
- `docs/engineering/`, `ADR/`, `.agent/skills/`, and CI/tooling enhancements

**Never port to `flutter-blueprint`:**
- Business features (`cashier`, `reports`, `checkout`, domain-specific flows)
- Brand-specific widgets (`*WalletCard`, `*CheckoutButton`, vendor-specific sheets)
- Hardcoded production/staging URLs, client names, or proprietary icons/ornaments

## 2. Generalization Rules

1. **Rename symbols**: `<Brand>Button` / `Pos*` -> `App*`, `pos_lints` -> `app_lints`, `package:<app>/` -> `package:flutter_blueprint/`.
2. **Preserve neutrality**: Keep `AppTheme` neutral and `ApiHost` generic (`main`, `auth`, `assets`); never leak domain copy into `lib/l10n/*.arb` or docs.
3. **Sync tests 1:1**: Port or write corresponding unit, widget, and `expectAccessibilityGuidelines` tests under `test/` or `packages/app_lints/test/`.
4. **Update documentation**: Update `AGENTS.md`, `docs/engineering/*`, folder `README.md`s, create a new `ADR/` if an architectural decision changed, and record the entry in `CHANGELOG.md`.

## 3. Verification Gate Before Commit

```bash
cd packages/app_lints && fvm dart analyze && fvm dart test
cd ../..
fvm flutter gen-l10n
fvm flutter analyze
fvm flutter test
```
