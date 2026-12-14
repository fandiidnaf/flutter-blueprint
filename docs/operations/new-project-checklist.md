# New Project Checklist

Follow this checklist whenever creating a new application from `flutter-blueprint` (via GitHub **Use this template** or `git clone`).

## 1. Rename Package & Identifiers

- [ ] Update `name:` and `description:` in `pubspec.yaml` (e.g., `my_app`).
- [ ] Replace `package:flutter_blueprint/` imports across `lib/`, `test/`, `integration_test/`, and `docs/` with `package:<my_app>/`.
- [ ] Update `lib/core/config/env_config.dart` and `.config/*.example.json` with your real `APP_ID` and API base URLs (`MAIN_BASE_URL`, `AUTH_BASE_URL`, `ASSETS_BASE_URL`).
- [ ] Update Android `namespace`, `applicationId`, and `resValue("string", "app_name", ...)` in `android/app/build.gradle.kts`, and move `MainActivity.kt` package folder to match.
- [ ] Update iOS `PRODUCT_BUNDLE_IDENTIFIER` and `APP_DISPLAY_NAME` in `ios/Flutter/{Dev,Staging,Prod}.xcconfig` and `ios/Runner.xcodeproj/project.pbxproj`.
- [ ] Update VS Code (`.vscode/launch.json`) and Android Studio (`.idea/runConfigurations/*.xml`) display names.

## 2. Customize Design System & Localization

- [ ] Update `_lightColorScheme`, `_darkColorScheme`, and `AppExtendedColors` in `lib/core/theme/` to match your brand/Figma tokens.
- [ ] Replace `assets/fonts/` if your brand uses a different typeface, then run `fvm dart run build_runner build --delete-conflicting-outputs`.
- [ ] Adjust `l10n.yaml` (`preferred-supported-locales`, `template-arb-file`) and `LocaleCubit` default locale if needed.
- [ ] Replace app launcher icons & splash assets using `flutter_launcher_icons` / `flutter_native_splash`.

## 3. Clean Up Demo Slices & Add Real Features

- [ ] Keep `lib/features/example/` while onboarding engineers, or remove it once your first production feature is in place.
- [ ] Replace `HomePage` showcase content (`lib/features/home/`) and `MainShellTab` tabs (`lib/navigation/shell/main_shell_tab.dart`) with your app's primary navigation.
- [ ] Configure persistent session storage in `lib/core/di/core_module.dart` (replace `InMemorySessionStore`) and enforce auth redirects in `lib/navigation/app_router.dart`.
- [ ] Run `./init.zsh && fvm flutter analyze && fvm flutter test` and verify `cd packages/app_lints && fvm dart test`.
