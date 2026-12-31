# `core/widgets`

Shared, reusable Material 3 UI components used across multiple features, organized by functional topic (`buttons/`, `feedback/`, `inputs/`, `layout/`, `motion/`, `overlays/`, `pagination/`, plus cross-cutting root files).

## Structure & Responsibilities

- **Root**:
  - `app_network_image.dart`: `AppNetworkImage` — cached network image wrapper (`cached_network_image`) with calm placeholder, customizable `placeholder` / `errorWidget` slots, and `Assets.icons.icNoImage` fallback.
  - `widget_preview.dart`: `AppPreview` (`Preview` annotation subclass), `AppPreviewThemeData` (Light/Dark `AppTheme` + `Material` surface), `appPreviewLocalizationsEn` / `appPreviewLocalizationsId`, and `appPreviewWrapper` (clamped text scaling `0.85`–`2.0`).
- `buttons/`:
  - `app_button.dart`: `AppButton` (`.filled`, `.outlined`, `.tonal`, `.text`) — standardized Material 3 button with `AppButtonTone` (`primary`, `secondary`, `danger`, `warning`, `neutral`), `AppButtonSize` (`small` `32dp` min-height, `medium` `40dp` min-height with `HUG` expansion), `AppAdaptiveText`, `AppAnimatedPress` feedback, and layout-preserving `isLoading` state.
  - `app_adaptive_button_row.dart`: `AppAdaptiveButtonRow` — equal-width `Row` of `AppButton`s that automatically stacks vertically when labels or text scaling would wrap.
  - `app_adaptive_text.dart`: `AppAdaptiveText` — intrinsic-safe hybrid single-line scale-down (`0.85x`) with multi-line fallback before truncation.
- `feedback/`:
  - `app_empty_view.dart`: `AppEmptyView` — reusable empty-state view centered within `readableMaxWidth` using `Assets.illustrations.empty` (`excludeFromSemantics: true`) with optional `title`, `subtitle`, `button`, and `scrollable` pull-to-refresh support.
  - `app_error_view.dart`: `AppErrorView.page(...)`, `AppErrorView.inline(...)`, and `showAppErrorSnackBar(...)` (delegating to `AppToast.showFailure`) for calm, friendly M3 error UX with retry actions.
  - `app_overflow_tooltip.dart`: `AppOverflowTooltip` — conditional floating card overlay (`OverlayPortal`) around standard `Text` (SafeArea-bounded, adaptive `maxWidth`/`maxHeight`, conditional `Scrollbar`, 3s inactivity auto-dismiss, haptic feedback) showing full text on hover or long-press only when the text overflows (`didExceedMaxLines`).
  - `app_shimmer.dart`: `AppShimmer` & `AppShimmerBox` — reduced-motion-aware animated loading placeholder sweep.
  - `app_toast.dart`: `AppToast` & `AppToastCard` — centralized top-floating M3 toast backed by `toastification` (`info`, `success`, `warning`, `error`, `showPersistent`, `showFailure`) with upward swipe-to-dismiss and live-region accessibility semantics.
- `inputs/`:
  - `app_checkbox_tile.dart`: `AppCheckboxTile` — animated Material 3 rounded-square checkbox tile with tinted active container, reduced-motion transitions, and `>= 48dp` interactive target.
  - `app_text_form_field.dart`: `AppTextFormField` (including `.search(...)` and `.compact(...)`) — single shared Material 3 `StatefulWidget` `TextFormField` unifying interaction states (`enabled`, `focused`, `disabled`, `error`, `focusedError`, `showErrorText` / `hasError`, non-focusable read-only display guard, `onTapOutside` unfocus, reactive `showClearButton`, `isObscure` toggle).
  - `form_error_scroll_helper.dart`: `FormErrorScrollHelper` & `FormErrorTarget` — smooth auto-scroll & focus helper for off-screen validation errors.
  - `quantity_stepper.dart`: `QuantityStepper` — reusable `-`, editable `AppTextFormField.compact` (`hintText: '0'` when `0`, `maxQuantity` hard formatter guard, `expand: false`/`true`), `+` control.
  - `segmented_tab_switch.dart`: `SegmentedTabSwitch<T>` — 2+ option pill tab switcher with full `SemanticsRole.tabBar` / `SemanticsRole.tab` accessibility.
- `layout/`:
  - `app_dashed_divider.dart`: `AppDashedDivider` — horizontal dashed hairline divider following M3 outline tokens.
  - `app_header_background.dart`: `AppHeaderBackground` — reusable edge-to-edge top header gradient backdrop supporting 3 families (`AppHeaderStyle.mintSky`, `skyBlue`, `brand`) and 3 adaptive sizes (`compact`, `medium`, `tall`).
  - `app_sticky_action_bottom_bar.dart`: `AppStickyActionBottomBar` — sticky top-rounded surface confirmation bar hosting a full-width `AppButton.filled` inside `SafeArea(top: false)`.
  - `app_version_footer.dart`: `AppVersionInfo` & `AppVersionFooter` — centered flavor-aware app-version footer (`<appTitle> v<version> (<build>) · <flavor>` on non-prod builds).
  - `responsive_builder.dart`: `ResponsiveBuilder` (`LayoutBuilder`-based M3 `AppWindowSize` brancher with `expanded -> medium -> compact` fallback).
  - `tab_placeholder_view.dart`: `TabPlaceholderView` — shared adaptive M3 placeholder card used across scaffolded feature pages and shell tab placeholders.
- `motion/`:
  - `app_animated_chevron.dart`: `AppAnimatedChevron` — reduced-motion-aware 180-degree rotating chevron for dropdown/picker fields.
  - `app_animated_counter.dart`: `AppAnimatedCounter` — smooth numeric tween using `AppMotion` tokens.
  - `app_animated_entrance.dart`: `AppAnimatedEntrance` — one-shot fade + slide entrance with `Interval`-based stagger capped at `AppMotion.maxStaggerIndex` (`4`).
  - `app_animated_press.dart`: `AppAnimatedPress` — tactile `0.97` press-scale wrapper preserving pointer/gesture handling with zero tap delay.
  - `app_animated_switcher.dart`: `AppAnimatedSwitcher` — snappy, reduced-motion-aware `AnimatedSwitcher` (`AppSwitcherStyle.fade`, `fadeSlide`, `fadeScale`).
  - `app_gleam_badge.dart`: `AppGleamBadge` & `AppGleamBadgeState` — animated pill badge with periodic subtle scale pulse and diagonal gleam sweep (reduced-motion static fallback).
  - `app_staggered_dots_wave.dart`: `AppStaggeredDotsWave` — pure-Flutter 5-bar staggered loading wave with reduced-motion static fallback.
- `overlays/`:
  - `app_bottom_sheet.dart`: `showAppBottomSheet` & `AppBottomSheet` — top-accented M3 sheet stripping inherited `MediaQuery` vertical padding from scrollable bodies.
  - `app_dialog.dart`: `showAppDialog`, `showAppConfirmDialog`, `showAppInfoDialog`, and `AppDialog` (`.confirm`, `.info`, `.custom`) using `AppAdaptiveButtonRow` and scroll-safe bodies.
  - `app_exit_confirmation_dialog.dart`: `showAppExitConfirmationDialog` — neutral exit confirmation dialog invoked by `MainShellPage` on Back presses at the Home tab.
  - `app_loading_dialog.dart`: `showAppLoadingDialog`, `runWithAppLoadingDialog`, `AppLoadingDialogListener`, & `AppLoadingDialog` — non-dismissible blocking loader removing its exact `RawDialogRoute` safely during redirects.
  - `app_selection_bottom_sheet.dart`: `showAppSelectionBottomSheet`, `AppSelectionSheetContent`, & `AppSelectionOption<T>` — searchable single-select sheet supporting shimmer loading, pull-to-refresh, and retry states.
- `pagination/`:
  - `app_paged_list_view.dart`: `AppPagedListView<T>` — controller-free paginated `ListView.separated` consuming `AppPagingState<T>` with pull-to-refresh, threshold load-more, empty/error states, and retry guard.
  - `app_pagination_footer.dart`: `AppPaginationFooter` — standalone load-more spinner, inline error retry, and optional end-of-list caption.
  - `sliver_paged_footer.dart`: `SliverPagedFooter` — sliver adapter wrapping `AppPaginationFooter` for `CustomScrollView` / `SliverGrid`.

## Rule

Only add a widget here when **2 or more features** share it or when it provides a cross-cutting standard like error UX or shared `@AppPreview` scaffolding. Place new topic files into an existing subfolder (or create a new topic subfolder once a group has `>= 2` files).
