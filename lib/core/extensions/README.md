# `core/extensions`

Ergonomic Material 3, extended color, and localization extensions on `BuildContext` and `TextStyle?`.

## Files & Responsibilities

- `build_context_ext.dart`: `context.theme`, `context.textTheme`, `context.colorScheme`, `context.extendedColors`, `context.l10n`, and responsive helpers (`screenSize`, `windowSize`, `isCompact`, `isMedium`, `isExpanded`, `isLandscape`, `isCompactHeight`).
- `text_style_ext.dart`: `.withColor(Color)`, `.withWeight(FontWeight)`.

## Usage

```dart
Text(
  context.l10n.appTitle,
  style: context.textTheme.titleMedium
      ?.withWeight(FontWeight.w600)
      .withColor(context.extendedColors.textPrimary),
)
```
