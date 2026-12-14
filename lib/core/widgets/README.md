# `core/widgets`

Shared, reusable Material 3 UI components used across multiple features, organized by functional topic (`buttons/`, `feedback/`, `inputs/`, `layout/`, `motion/`, plus cross-cutting root files).

## Structure & Responsibilities

- **Root**:
  - `app_network_image.dart`: `AppNetworkImage` — cached network image wrapper (`cached_network_image`) with calm placeholder and `Assets.icons.icNoImage` fallback.
  - `widget_preview.dart`: `AppPreview` (`Preview` annotation subclass), `AppPreviewThemeData` (Light/Dark `AppTheme` + `Material` surface), `appPreviewLocalizationsEn` / `appPreviewLocalizationsId`, and `appPreviewWrapper` (clamped text scaling `0.85`–`2.0`).
- `buttons/`:
  - `app_button.dart`: `AppButton` (`.filled`, `.outlined`, `.tonal`, `.text`) — standardized Material 3 button with `AppButtonTone` (`primary`, `secondary`, `danger`, `warning`, `neutral`), `AppButtonSize` (`small` `32dp` min-height, `medium` `40dp` min-height with `HUG` expansion), `AppAnimatedPress` feedback, and layout-preserving `isLoading` state.
- `feedback/`:
  - `app_empty_view.dart`: `AppEmptyView` — reusable empty-state view centered within `readableMaxWidth` using `Assets.illustrations.empty` (`excludeFromSemantics: true`) with optional `title`, `subtitle`, `button`, and `scrollable` pull-to-refresh support.
  - `app_error_view.dart`: `AppErrorView.page(...)`, `AppErrorView.inline(...)`, and `showAppErrorSnackBar(...)` for calm, friendly M3 error UX with retry actions.
  - `app_overflow_tooltip.dart`: `AppOverflowTooltip` — conditional floating card overlay (`OverlayPortal`) around standard `Text` (SafeArea-bounded, adaptive `maxWidth`/`maxHeight`, conditional `Scrollbar`, 3s inactivity auto-dismiss, haptic feedback) showing full text on hover or long-press only when the text overflows (`didExceedMaxLines`).
- `inputs/`:
  - `app_text_form_field.dart`: `AppTextFormField` (including `.search(...)` and `.compact(...)`) — single shared Material 3 `StatefulWidget` `TextFormField` unifying interaction states (`enabled`, `focused`, `disabled`, `error`, `focusedError`, `onTapOutside` unfocus, reactive `showClearButton`, `isObscure` toggle).
  - `quantity_stepper.dart`: `QuantityStepper` — reusable `-`, editable `AppTextFormField.compact` (`hintText: '0'` when `0`, `maxQuantity` hard formatter guard, `expand: false`/`true`), `+` control.
  - `segmented_tab_switch.dart`: `SegmentedTabSwitch<T>` — 2+ option pill tab switcher with full `SemanticsRole.tabBar` / `SemanticsRole.tab` accessibility.
- `layout/`:
  - `app_dashed_divider.dart`: `AppDashedDivider` — horizontal dashed hairline divider following M3 outline tokens.
  - `app_header_background.dart`: `AppHeaderBackground` — reusable edge-to-edge top header gradient backdrop supporting 3 families (`AppHeaderStyle.mintSky`, `skyBlue`, `brand`) and 3 adaptive sizes (`compact`, `medium`, `tall`).
  - `app_sticky_action_bottom_bar.dart`: `AppStickyActionBottomBar` — sticky top-rounded surface confirmation bar hosting a full-width `AppButton.filled` inside `SafeArea(top: false)`.
  - `responsive_builder.dart`: `ResponsiveBuilder` (`LayoutBuilder`-based M3 `AppWindowSize` brancher with `expanded -> medium -> compact` fallback).
  - `tab_placeholder_view.dart`: `TabPlaceholderView` — shared adaptive M3 placeholder card used across scaffolded feature pages and shell tab placeholders.
- `motion/`:
  - `app_animated_counter.dart`: `AppAnimatedCounter` — smooth numeric tween using `AppMotion` tokens.
  - `app_animated_entrance.dart`: `AppAnimatedEntrance` — one-shot fade + slide entrance with `Interval`-based stagger capped at `AppMotion.maxStaggerIndex` (`4`).
  - `app_animated_press.dart`: `AppAnimatedPress` — tactile `0.97` press-scale wrapper preserving pointer/gesture handling with zero tap delay.
  - `app_animated_switcher.dart`: `AppAnimatedSwitcher` — snappy, reduced-motion-aware `AnimatedSwitcher` (`AppSwitcherStyle.fade`, `fadeSlide`, `fadeScale`).

## Rule

Only add a widget here when **2 or more features** share it or when it provides a cross-cutting standard like error UX or shared `@AppPreview` scaffolding. Place new topic files into an existing subfolder (or create a new topic subfolder once a group has `>= 2` files).
