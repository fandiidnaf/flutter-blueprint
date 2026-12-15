# Changelog

All notable template updates and generalizations synced into `flutter-blueprint` are documented here.

## [1.0.1] - 2026-12-15

### Security & Tooling
- **Gradle 9.9.4-all (`GHSA-586q-8676-p43g`):** Upgraded Android Gradle wrapper to `9.9.4-all` with SHA-256 verification and updated Android Gradle Plugin to `9.5.3` with `android.newDsl=true` and `android.builtInKotlin=true` (matching `pesantrenqu-mpos-mobile-v2`).
- **Template Sync & Dependencies:** Synced dependency constraints and lockfiles to latest compatible releases (`material_ui` `^1.14.0`, `go_router` `^18.2.1`, `flutter_svg` `^2.6.0`, `bloc` `^9.2.3`, `flutter_bloc` `^9.1.3`, `bloc_test` `^10.0.2`, `build_runner` `^2.17.1`, `flutter_gen_runner` `^5.15.1`), updated documentation website, and bumped package version to `1.0.1+1`.

## [1.0.0] - 2026-12-14

### Added
- Initial `flutter-blueprint` template baseline extracted and generalized from `pesantrenqu-mpos-mobile-v2`.
- Multi-flavor (`dev`, `staging`, `prod`) Android/iOS setup, `.config/*.example.json`, `init.zsh`, `tool/{setup_env,run}.sh`, VS Code & Android Studio run configurations, and GitHub Actions CI.
- `packages/app_lints` (`analysis_server_plugin`) with 11 architecture, M3 token, l10n, routing, motion, and scroll lint rules + unit test suite.
- Pure 3-layer Clean Architecture core (`config`, `di`, `error`, `network`, `storage`, `services`, `extensions`, `utils`, `theme`, `widgets`) with neutral Material 3 Light/Dark palette, `AppMotion`, `gen-l10n` (`en`/`id`), and `@AppPreview` support.
- Adaptive 3-tab `MainShellPage` (`HomePage` layout & component showcase, `ExamplePage` Clean Architecture demo, `SettingsPage` theme/locale switcher) with `AppBottomNavigationBar` and `AppNavigationRail`.
- Full unit, widget, accessibility (`expectAccessibilityGuidelines`), and boot integration tests.
- Complete engineering docs, ADRs (`0001`, `0002`), operations guides (`new-project-checklist.md`, `template-sync.md`), and `.agent/skills/` (`clean-arch-feature`, `conventional-commit`, `figma-slicing`, `flutter-docs-lookup`, `pubspec-upgrade`, `template-sync`).
