# `core/theme`

Material Design 3 theme, neutral semantic color tokens (`ColorScheme` + `AppExtendedColors`), official M3 spacing/radius/motion tokens, and runtime theme/locale state cubits.

## Files & Responsibilities

- `app_theme.dart`: `AppTheme.light()` and `AppTheme.dark()` (complete M3 `ColorScheme` + 15 `PlusJakartaSans` M3 `TextTheme` roles + `AppExtendedColors` extension + edge-to-edge `systemOverlayStyleFor`).
- `app_extended_colors.dart`: `AppExtendedColors` (`ThemeExtension`) holding semantic status (`success*`, `warning*`), `gradient*`, `headerMint*`, `headerSky*`, `primaryVariant`, `text*`, and surface/background tokens.
- `app_breakpoints.dart`: Material 3 `AppBreakpoints` (`compactMaxWidth`, `mediumMaxWidth`, `compactMaxHeight`, `readableMaxWidth`, `readableHorizontalPadding`) and `AppWindowSize` (`compact`, `medium`, `expanded`).
- `app_spacing.dart`: Official M3 8dp baseline spacing scale (`space0`..`space900`).
- `app_radius.dart`: Official M3 shape scale (`none`..`extraExtraLarge`, `full`) and `BorderRadius` helpers.
- `app_motion.dart`: Snappy Material 3 motion tokens (`AppMotion.fast`, `medium`, `slow`, `emphasis`, M3 curves) and reduced-motion helpers (`isReducedMotion`, `resolveDuration`, `staggerDelay`).
- `theme_mode_cubit.dart`: `ThemeModeCubit` controlling `ThemeMode` (defaults to `ThemeMode.light`).
- `locale_cubit.dart`: `LocaleCubit` controlling active `Locale` (`en` / `id`, defaults to `en`).
