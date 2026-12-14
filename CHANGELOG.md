# Changelog

All notable template updates and generalizations synced into `flutter-blueprint` are documented here.

## [1.0.0] - 2026-12-14

### Added
- Initial `flutter-blueprint` template baseline extracted and generalized from `pesantrenqu-mpos-mobile-v2`.
- Multi-flavor (`dev`, `staging`, `prod`) Android/iOS setup, `.config/*.example.json`, `init.zsh`, `tool/{setup_env,run}.sh`, VS Code & Android Studio run configurations, and GitHub Actions CI.
- `packages/app_lints` (`analysis_server_plugin`) with 11 architecture, M3 token, l10n, routing, motion, and scroll lint rules + unit test suite.
- Pure 3-layer Clean Architecture core (`config`, `di`, `error`, `network`, `storage`, `services`, `extensions`, `utils`, `theme`, `widgets`) with neutral Material 3 Light/Dark palette, `AppMotion`, `gen-l10n` (`en`/`id`), and `@AppPreview` support.
- Adaptive 3-tab `MainShellPage` (`HomePage` layout & component showcase, `ExamplePage` Clean Architecture demo, `SettingsPage` theme/locale switcher) with `AppBottomNavigationBar` and `AppNavigationRail`.
- Full unit, widget, accessibility (`expectAccessibilityGuidelines`), and boot integration tests.
- Complete engineering docs, ADRs (`0001`, `0002`), operations guides (`new-project-checklist.md`, `template-sync.md`), and `.agent/skills/` (`clean-arch-feature`, `conventional-commit`, `figma-slicing`, `flutter-docs-lookup`, `pubspec-upgrade`, `template-sync`).
