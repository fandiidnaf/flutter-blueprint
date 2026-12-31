# Design System & Localization Guide — Material 3 Native

`flutter-blueprint` follows the **official Material Design 3 (M3) specification** using Flutter's built-in `material_ui` library (`package:material_ui/material_ui.dart`).

---

## 1. Core Principles

1. **Pure M3 Roles + Typed `ThemeExtension`**: Use M3 `ColorScheme` and `TextTheme` directly. Semantic/gradient roles outside `ColorScheme` live in `AppExtendedColors` (`context.extendedColors`).
2. **Standard `Text` Widget**: Always use Flutter's built-in `Text(...)` with `context.textTheme.*` and `.withColor(...)` / `.withWeight(...)`. **Never** create custom `AppText` wrappers.
3. **Light + Dark Mode Ready**: `BlueprintApp` configures `AppTheme.light()` and `AppTheme.dark()` via `ThemeModeCubit`.
4. **Official M3 Spacing, Shape & Motion Tokens**: Use `AppSpacing`, `AppRadius`, and `AppMotion` tokens—no magic numbers or hardcoded colors in feature/navigation UI.

---

## 2. Color System (`ColorScheme` & `AppExtendedColors`)

- `AppTheme.light()` and `AppTheme.dark()` define complete M3 `ColorScheme` palettes plus `AppExtendedColors` (`success*`, `warning*`, `gradient*`, `headerMint*`, `headerSky*`, `primaryVariant`, `background`, `onBackground`, `surfaceVariant`, `textPrimary`, `textSecondary`, `textMuted`).
- **Rule**: Never write `Color(0xFF...)`, `Colors.*` (except `Colors.transparent`), or `CupertinoColors.*` inside `lib/features/**` or `lib/navigation/**` (enforced as `ERROR` by `hardcoded_ui_colors`).

---

## 3. Typography (`TextTheme`) & Accessibility (4 Pillars)

All 15 official M3 type roles are configured in `AppTheme` using the bundled **`PlusJakartaSans`** variable font (`FontFamily.plusJakartaSans` via `flutter_gen`).
Never hardcode `fontSize` in `TextStyle(...)` or `.copyWith(fontSize: ...)` inside feature/navigation UI (`hardcoded_font_sizes`).

### Accessibility 4 Pillars
1. **Text Scaling**: `BlueprintApp` applies `MediaQuery.withClampedTextScaling(minScaleFactor: 0.85, maxScaleFactor: 2.0)` once at the root. Never override or disable text scaling in features.
2. **Semantics**:
   - Mark headings with `Semantics(header: true, child: Text(...))`.
   - Mark live error/status containers with `Semantics(liveRegion: true, container: true)`.
   - Exclude decorative icons/SVGs paired with text (`excludeFromSemantics: true` / `ExcludeSemantics`).
   - Provide `tooltip:` / `semanticsLabel:` on icon-only controls.
   - Use `MergeSemantics`, `SemanticsRole.tabBar` / `SemanticsRole.tab`, and `MaterialLocalizations.of(context).tabLabel(...)` for custom tabs.
3. **Minimum Touch Targets**: Interactive controls must be at least **`48×48dp`** (`kMinInteractiveDimension`), except intentionally compact controls (`QuantityStepper`, `SegmentedTabSwitch`).
4. **Contrast & Test Gate**: Assert `await expectAccessibilityGuidelines(tester)` in widget tests.

---

## 4. Responsive Layout & Edge-to-Edge Policy

- **M3 Window Size Classes (`AppBreakpoints`, `AppWindowSize`)**:
  - `compact` (`width < 600dp`): Bottom navigation bar (`AppBottomNavigationBar`), single-column layout.
  - `medium` (`600 <= width < 840dp` or `height < 480dp`): Collapsed scrollable `AppNavigationRail`.
  - `expanded` (`width >= 840dp` and `height >= 480dp`): Extended scrollable `AppNavigationRail`.
- **Prefer `ListView` over `SingleChildScrollView(Column)`** (`avoid_single_child_scroll_view_column`).
- **Edge-to-Edge & SafeArea**:
  - `bootstrapApp` enables `SystemUiMode.edgeToEdge`, and `AppTheme.systemOverlayStyleFor` sets transparent system bars.
  - Never wrap an outer `Scaffold` in `SafeArea`. Keep backgrounds/gradients flowing edge-to-edge (e.g., `AppHeaderBackground`) and place `SafeArea` inside `Scaffold.body` or `bottomNavigationBar` (`SafeArea(top: false)`).
- **Native Adaptive Back Icons**: Always use Flutter's built-in `BackButton` or `BackButtonIcon()` inside top-bar `IconButton`s (wrapped in `ExcludeSemantics` with localized `tooltip:` and `>= 48×48dp` target) so Android and iOS render native platform back icons.

---

## 5. Spacing (`AppSpacing`), Radius (`AppRadius`) & Motion (`AppMotion`)

- **`AppSpacing`**: 8dp baseline grid (`space0`..`space900`, `space100 = 8.0`). Enforced by `spacing_tokens`.
- **`AppRadius`**: Official M3 shape tokens (`none`..`extraExtraLarge`, `full` + `*Border` helpers). Enforced by `radius_tokens`.
- **`AppMotion`**:
  - Durations: `zero` (`0ms`), `fast` (`100ms`), `medium` (`200ms`), `slow` (`300ms`), `emphasis` (`400ms`), `staggerStep` (`35ms`, capped at `maxStaggerIndex = 4`).
  - Curves: `standard`, `emphasizedDecelerate`, `emphasizedAccelerate`, `decelerate`, `accelerate`, `pop`.
  - Always respect `MediaQuery.disableAnimationsOf(context)` via `AppMotion.resolveDuration` / `AppMotion.isReducedMotion` and shared widgets (`AppAnimatedCounter`, `AppAnimatedEntrance`, `AppAnimatedPress`, `AppAnimatedSwitcher`, `AppAnimatedChevron`, `AppPageTransitions.adaptive` / `fadeThrough`).

---

## 6. Internationalization (`gen-l10n`)

- Configured via `l10n.yaml` (`template-arb-file: app_en.arb`, `supportedLocales: [en, id]`, `output-dir: lib/l10n/gen`).
- Access strings via `context.l10n.*` (enforced by `hardcoded_ui_strings`).
- Spread `GlobalMaterialLocalizations.delegates` from `package:material_ui/material_ui.dart` alongside `AppLocalizations.delegate`.

---

## 7. Widget Previews (`@AppPreview`)

Use `@AppPreview(...)` from `package:flutter_blueprint/core/widgets/widget_preview.dart` instead of raw `@Preview(...)` so previews automatically mount `AppTheme`, `AppLocalizations`, and `0.85–2.0` text-scale clamping. Run with `fvm flutter widget-preview start` (and if root `pubspec.yaml` ever carries ADR-approved `dependency_overrides`, sync `.widget_preview/pubspec.yaml` via `sh tool/sync_widget_preview_overrides.sh`).

---

## 8. Figma Auto Layout (`HUG` / `FIXED` / `FILL`) & Form Input Standard

- **`"HUG"` / `"FIXED"` / `"FILL"`**: Let `Padding` + child sizing determine `"HUG"` nodes organically (no hardcoded height boxes), lock dimensions only on `"FIXED"` nodes, and use `Expanded`/`Flexible`/`CrossAxisAlignment.stretch` on `"FILL"`.
- **Text Inputs**: Always use `AppTextFormField` / `AppTextFormField.search` (`lib/core/widgets/inputs/`), never standalone raw `TextField`.
- **Input Actions & Numeric Validation**:
  - Every editable `AppTextFormField` / `TextFormField` in `lib/features/**` and `lib/navigation/**` MUST set `textInputAction:` explicitly (`text_field_input_action` `ERROR` rule).
  - Every numeric/phone field (`TextInputType.phone`, `.number`, `.numberWithOptions`) MUST configure non-empty `inputFormatters:` AND `validator:` / `errorText:` (`numeric_input_validation` `ERROR` rule).
  - Validate emails with `EmailValidator` (`lib/core/utils/email_validator.dart`). Picker fields opening bottom sheets should render `AppAnimatedChevron(isExpanded: ...)` (`lib/core/widgets/motion/app_animated_chevron.dart`).
- **Scrollable Form Error Reveal (`FormErrorScrollHelper`)**:
  - Use `FormErrorScrollHelper` + `FormErrorTarget` (`lib/core/widgets/inputs/form_error_scroll_helper.dart`) to smoothly reveal off-screen invalid fields (`AppMotion.slow` + `AppMotion.decelerate`, respecting reduced motion) without jumping when already visible. Pass caller-managed `FocusNode` only for editable inputs, and pass `scrollController:` on lazy/multi-item `ListView`s.

---

## 9. Standardized Overlays, Shimmers & Toasts (`overlays/` & `feedback/`)

Never call raw `showModalBottomSheet`, `showDialog`, `showGeneralDialog`, or construct `Dialog`, `AlertDialog`, or `BottomSheet` outside `lib/core/widgets/` and `lib/core/theme/`, and never use raw `SnackBar`, `ScaffoldMessenger`, `.showSnackBar`, or `.hideCurrentSnackBar` anywhere in `lib/**` (`avoid_raw_modals_and_snackbars`, `ERROR`). Never import `package:toastification/` outside `lib/core/widgets/feedback/` and `lib/app.dart` (`restricted_imports`, `ERROR`).

- **Bottom Sheets (`lib/core/widgets/overlays/app_bottom_sheet.dart`, `app_selection_bottom_sheet.dart`)**:
  - Rounded top `AppRadius.large`, `4dp` top accent border (`AppBottomSheetTone`), `SafeArea(top: false)`, keyboard `viewInsets`, `Semantics(header: true)`, close button, and optional `footer`.
  - Use `showAppBottomSheet<T>(..., routeName: ...)` or `showAppSelectionBottomSheet<T>(..., searchable: ..., isLoading: ..., failure: ..., onRefresh: ...)` (supports shimmer loading, pull-to-refresh, and retry).
- **Dialogs (`lib/core/widgets/overlays/app_dialog.dart`, `app_exit_confirmation_dialog.dart`, `app_loading_dialog.dart`)**:
  - Uses `showGeneralDialog` with reduced-motion-aware fade+scale transition and `AppAdaptiveButtonRow` (`lib/core/widgets/buttons/app_adaptive_button_row.dart`) so long localized actions stack cleanly at `2.0x` text scale.
  - Variants: `showAppConfirmDialog` (`AppDialog.confirm`), `showAppInfoDialog` (`AppDialog.info`), `showAppDialog` (`AppDialog.custom`), `showAppExitConfirmationDialog`, and blocking `AppLoadingDialog` (`runWithAppLoadingDialog` / `AppLoadingDialogListener` backed by `AppStaggeredDotsWave`, removing its exact `RawDialogRoute` safely during redirects).
- **Toasts & Shimmers (`lib/core/widgets/feedback/app_toast.dart`, `app_shimmer.dart`)**:
  - Backed by `toastification ^3.2.2` wrapped once in `ToastificationWrapper(config: AppToast.defaultConfig)` inside `BlueprintApp` (and `test/helpers/pump_app.dart`).
  - Renders at `Alignment.topCenter`, `maxToastLimit: 1`, `AppBreakpoints.readableMaxWidth`, `AppRadius.mediumBorder`, `Semantics(liveRegion: true, container: true)`, upward swipe-to-dismiss, optional close & retry buttons, and 4 M3 tones (`info`, `success`, `warning`, `error`).
  - Use `AppToast.show(...)`, `AppToast.showPersistent(...)`, and `AppToast.showFailure(...)` (or `showAppErrorSnackBar`). `NetworkErrorNotifier` forwards deduplicated unguarded failures to `AppToast.showFailure` inside `BlueprintApp`.
  - Use `AppShimmer` / `AppShimmerBox` for loading skeleton placeholders with reduced-motion static fallback.
