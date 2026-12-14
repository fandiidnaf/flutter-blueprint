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

3. **Standardize Inputs & Buttons on Core Components**:
   - Always use **`TextFormField`** (never raw `TextField`) via `lib/core/widgets/inputs/` (`AppTextFormField`, `AppTextFormField.search`, `AppTextFormField.compact`).
   - Do **not** customize colors, borders, radii, padding, or text styles per caller—rely on `AppTextFormField` + `AppTheme.inputDecorationTheme` for consistent M3 states (`enabled`, `focused`, `disabled`, `error`, `onTapOutside` unfocus).
   - Always use shared **`AppButton`** (`.filled`, `.outlined`, `.tonal`, `.text`) for standard action buttons.

4. **Theme Tokens & Scroll Safety**:
   - Map colors/spacing/radii/motion strictly through `context.colorScheme`, `context.extendedColors`, `context.textTheme`, `AppSpacing`, `AppRadius`, and `AppMotion`.
   - Use `ListView` (never vertical `SingleChildScrollView(child: Column(...))`), and wrap scrollable feeds with `RefreshIndicator` + `AlwaysScrollableScrollPhysics`.
