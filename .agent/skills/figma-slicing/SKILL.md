---
name: figma-slicing
description: Translate Figma Auto Layout sizing (`HUG`, `FIXED`, `FILL`), color/type tokens, and form controls into responsive Material 3 Flutter UI without hardcoding HUG containers or violating `app_lints`.
---

# Figma 1:1 Slicing Standard (`flutter_blueprint`)

Follow these rules whenever translating screens or components from Figma via `figwright` (`get_design_context` / `get_screenshot`) into Flutter code:

1. **Ground Every Measurement via `get_design_context` First**:
   - Inspect `layout`, `layoutSizingHorizontal`, `layoutSizingVertical`, `boundVariables`, `globalVars`, and `cornerRadius` on the actual Figma nodes—never guess pixel values from screenshots alone.

2. **Respect Figma Auto Layout Sizing Modes (`HUG` vs `FIXED` vs `FILL`)**:
   - **`"HUG"` -> Natural Intrinsic Sizing (NEVER Hardcode Fixed Dimensions)**:
     - Build from `Padding` + child intrinsic size (`Row`/`Column` with `mainAxisSize: MainAxisSize.min`, `Wrap`, or horizontal `SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(...))` for pill/chip strips).
     - **NEVER** wrap a `"HUG"` node in `SizedBox(height: ...)` or fixed `height`/`width` constraints—the widget must expand naturally under OS text scaling (`0.85–2.0`) and multi-line text.
   - **`"FIXED"` -> Explicit Size Allowed**:
     - Use fixed dimensions (`SizedBox(width: ..., height: ...)` / `AspectRatio`) **only** when Figma marks the node `"FIXED"` (e.g., `64×64` thumbnails, `24×24` stepper buttons, `48×48` icon buttons).
   - **`"FILL"` -> Expand to Parent Bounds**:
     - Emit `Expanded`, `Flexible`, `double.infinity`, or `CrossAxisAlignment.stretch`.

3. **Standardize Inputs, Buttons & Scroll-to-Error Reveal**:
   - Always use **`TextFormField`** (never raw `TextField`) via `lib/core/widgets/inputs/` (`AppTextFormField`, `AppTextFormField.search`, `AppTextFormField.compact`).
   - Always pass an explicit `textInputAction:` on editable fields (`text_field_input_action`, `ERROR`), and provide non-empty `inputFormatters:` + `validator:`/`errorText:` on `number`/`phone` fields (`numeric_input_validation`, `ERROR`). Animate picker/dropdown chevrons with `AppAnimatedChevron`.
   - Do **not** customize colors, borders, radii, padding, or text styles per caller—rely on `AppTextFormField` + `AppTheme.inputDecorationTheme` for consistent M3 states (`enabled`, `focused`, `disabled`, `error`, `onTapOutside` unfocus) and `"HUG"` sizing across all screens.
   - For scrollable forms, wire `FormErrorScrollHelper.scheduleScrollToFirstError` (`lib/core/widgets/inputs/form_error_scroll_helper.dart`) with top-to-bottom `FormErrorTarget` entries (attaching `focusNode` only to editable inputs and passing `scrollController:` if targets can be lazily evicted).
   - Always use shared **`AppButton`** (`.filled`, `.outlined`, `.tonal`, `.text`) + `AppAdaptiveButtonRow` for standard action buttons.

4. **Overlays, Theme Tokens & Scroll Safety**:
   - Map colors/spacing/radii/motion strictly through `context.colorScheme`, `context.extendedColors`, `context.textTheme`, `AppSpacing`, `AppRadius`, and `AppMotion`.
   - **Top Header Back Icons**: Do **not** export custom back-arrow SVGs or hardcode `Icons.arrow_back`; always use Flutter's built-in adaptive **`BackButton`** or **`BackButtonIcon()`** (wrapped in `ExcludeSemantics` inside a `48×48dp` `IconButton` with a localized `tooltip:`).
   - Always use centralized overlays & feedback (`showAppBottomSheet`, `showAppSelectionBottomSheet`, `showAppDialog` / `Confirm` / `Info`, and `AppToast.show` / `showFailure`) instead of raw Flutter modal/snackbar calls (`avoid_raw_modals_and_snackbars`, `ERROR`).
   - Flatten children directly inside `ListView` (never vertical `SingleChildScrollView(child: Column(...))` or `ListView(children: [Column(...)])`) and center readable widths via `LayoutBuilder` + `AppBreakpoints.readableHorizontalPadding` on `ListView.padding`; on `CustomScrollView` + `SliverFillRemaining(hasScrollBody: false)`, always set `mainAxisSize: MainAxisSize.min` on vertical `Column`s (`avoid_nested_scroll_column_or_width_wrapper`, `ERROR`). Wrap scrollable feeds with `RefreshIndicator` + `AlwaysScrollableScrollPhysics`.
