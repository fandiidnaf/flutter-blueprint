---
name: flutter-blueprint
description: Architectural Specification Folio documentation site for flutter-blueprint.
colors:
  cobalt-signal: "#2B44B3"
  cobalt-deep: "#1E3299"
  cobalt-light: "#93AEFF"
  cobalt-wash: "#EEF2FF"
  paper-ground: "#FAF9F6"
  paper-surface: "#FFFFFF"
  paper-muted: "#F2F0EC"
  ink-primary: "#161B26"
  ink-secondary: "#434B59"
  hairline-border: "#DDDAD3"
  obsidian-ground: "#0E1117"
  obsidian-surface: "#151A23"
  obsidian-ink: "#EFF2F7"
  status-error: "#B42318"
  status-warning: "#9A4A00"
  status-success: "#067647"
typography:
  display:
    fontFamily: "Bricolage Grotesque, system-ui, -apple-system, sans-serif"
    fontSize: "clamp(2.15rem, 3.8vw, 3.1rem)"
    fontWeight: 700
    lineHeight: 1.08
    letterSpacing: "-0.025em"
  heading:
    fontFamily: "Bricolage Grotesque, system-ui, -apple-system, sans-serif"
    fontSize: "clamp(1.55rem, 2.5vw, 2rem)"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "-0.02em"
  body:
    fontFamily: "Work Sans, system-ui, -apple-system, sans-serif"
    fontSize: "1rem"
    fontWeight: 400
    lineHeight: 1.65
    letterSpacing: "0em"
  body-sm:
    fontFamily: "Work Sans, system-ui, -apple-system, sans-serif"
    fontSize: "0.9rem"
    fontWeight: 400
    lineHeight: 1.55
    letterSpacing: "0em"
  lead:
    fontFamily: "Work Sans, system-ui, -apple-system, sans-serif"
    fontSize: "1.125rem"
    fontWeight: 400
    lineHeight: 1.6
    letterSpacing: "0em"
  subhead:
    fontFamily: "Bricolage Grotesque, system-ui, -apple-system, sans-serif"
    fontSize: "1.15rem"
    fontWeight: 700
    lineHeight: 1.3
    letterSpacing: "0em"
  ui:
    fontFamily: "Work Sans, system-ui, -apple-system, sans-serif"
    fontSize: "0.875rem"
    fontWeight: 600
    lineHeight: 1.4
    letterSpacing: "0em"
  label:
    fontFamily: "JetBrains Mono, ui-monospace, SFMono-Regular, monospace"
    fontSize: "0.78rem"
    fontWeight: 600
    lineHeight: 1.4
    letterSpacing: "0em"
  label-xs:
    fontFamily: "JetBrains Mono, ui-monospace, SFMono-Regular, monospace"
    fontSize: "0.75rem"
    fontWeight: 600
    lineHeight: 1.4
    letterSpacing: "0em"
  mono:
    fontFamily: "JetBrains Mono, ui-monospace, SFMono-Regular, monospace"
    fontSize: "0.84rem"
    fontWeight: 400
    lineHeight: 1.6
    letterSpacing: "0em"
rounded:
  xs: "4px"
  sm: "6px"
  md: "10px"
  lg: "14px"
  pill: "999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "16px"
  lg: "24px"
  xl: "40px"
  xxl: "52px"
components:
  button-primary:
    backgroundColor: "{colors.cobalt-signal}"
    textColor: "#FFFFFF"
    rounded: "{rounded.sm}"
    padding: "9px 15px"
  button-primary-hover:
    backgroundColor: "{colors.cobalt-deep}"
    textColor: "#FFFFFF"
  button-ghost:
    backgroundColor: "{colors.paper-surface}"
    textColor: "{colors.ink-primary}"
    rounded: "{rounded.sm}"
    padding: "7px 12px"
  specimen-plate:
    backgroundColor: "{colors.paper-surface}"
    textColor: "{colors.ink-primary}"
    rounded: "{rounded.lg}"
    padding: "18px 20px"
---

# Design System: flutter-blueprint Documentation Folio

## Overview

**Creative North Star: "The Architectural Specification Folio"**

The `flutter-blueprint` website treats technical documentation as a calm, scannable engineering manual modeled directly after the Material 3 theme tokens inside the Flutter template itself. Rather than marketing fluff or gradient hero banners, content lives on quiet paper (`#FAF9F6`) or obsidian (`#0E1117`) surfaces framed by full 1px hairline borders, a sticky left shoulder index, and a thin guide-span masthead tracking reading depth.

Interactive components stay strictly functional—a live directory tree explorer, layer pipeline visualizer, token swatch comparator, and filterable `app_lints` code diff inspector—avoiding nested card stacks or purely decorative flourishes.

**Key Characteristics:**
- Self-hosted variable typography pairing geometric character (`Bricolage Grotesque`) with clear technical prose (`Work Sans`) and exact code (`JetBrains Mono`).
- Flat tonal elevation separated strictly by hairline borders and muted header strips rather than drop shadows.
- Equal-first Light and Dark themes sharing the Flutter project's calibrated cobalt-indigo palette with enforced >= 4.5:1 text contrast.

## Colors

High-legibility paper and obsidian grounds paired with a single calibrated cobalt-indigo brand accent (`#2B44B3` on light, `#93AEFF` on dark) and semantic CI status tones.

### Primary
- **Cobalt Signal** (`#2B44B3` light / `#93AEFF` dark): Primary actions, active section indicators, links, and focus outlines.
- **Cobalt Deep** (`#1E3299` light / `#B4C7FF` dark): Hover emphasis states and deep header gradient anchors.

### Neutral
- **Paper Ground / Obsidian Ground** (`#FAF9F6` / `#0E1117`): Document viewport background engineered to minimize prolonged reading glare.
- **Pure Surface / Obsidian Surface** (`#FFFFFF` / `#151A23`): Container plate surfaces and elevated interactive lists.
- **Hairline Border** (`#DDDAD3` / `#28303E`): 1px structural framing separating sidebar, masthead, and technical plates.

### Semantic
- **Status Error** (`#B42318` / `#F97066`), **Status Warning** (`#9A4A00` / `#FDB022`), **Status Success** (`#067647` / `#47CD89`): Used strictly on `app_lints` severity badges, Bad/Good diff headers, and clipboard confirmation feedback.

### Named Rules
**The Hairline Clarity Rule.** Separate every specimen plate and table row with complete `1px solid` hairline borders rather than ambient shadows or one-sided accent stripes.

## Typography

**Display / Body / Label-Mono Fonts:** `"Bricolage Grotesque"` for display and section headers, `"Work Sans"` for prose documentation, and `"JetBrains Mono"` for CLI commands, paths, Dart code snippets, and lint tags—all served locally as `.woff2` variable subsets.

### Hierarchy
- **Display** (`700`, `clamp(2.15rem, 3.8vw, 3.1rem)`, `1.08` line-height, `-0.025em` tracking): Single page thesis headline anchored in the hero viewport.
- **Section Heading** (`700`, `clamp(1.5rem, 2.4vw, 1.9rem)`, `1.2` line-height, `-0.02em` tracking, `text-wrap: balance`): Clean unnumbered documentation chapter titles standing on weight and spacing alone.
- **Body** (`400`, `1rem`, `1.65` line-height, `64ch` max prose column): Technical prose constrained for sustained reading comfort.
- **UI Labels** (`Work Sans`, `500`/`600`, `0.75rem`..`0.85rem`): Nav links, table headers, filter tabs, buttons, and specimen titles stay in `Work Sans` so monospace reads strictly as code.
- **Code & Technical Data** (`JetBrains Mono`, `400`/`600`, `0.78rem`..`0.84rem`, `1.6` line-height): Commands, file paths, identifiers, version tags, hex values, and Dart diffs.

## Layout

Two-column asymmetric folio grid (`236px` sticky left shoulder rail + fluid reading column inside a `1320px` max container with `24px` outer gutters). Below `1020px`, the shoulder rail collapses cleanly behind an accessible toggle in the `58px` running masthead; below `760px`, explorer split panes and two-column plates stack vertically, and specification tables transform into stacked labeled rows to prevent horizontal clipping.

## Elevation & Depth

No box shadows are used anywhere on the documentation surface. Hierarchy relies entirely on subtle surface steps (`--bg` -> `--surface` -> `--surface-muted`) bordered by crisp 1px hairlines.

## Shapes

Controlled, understated radii match the Flutter `AppRadius` progression proportionally: `6px` on buttons, nav links, and badges (`sm`), `10px` on code panels and callouts (`md`), `14px` on major interactive specimen plates (`lg`), and `999px` on metadata pills.

## Components

- **Running Masthead**: `58px` sticky bar displaying the `28px` rounded-square brand mark, live scroll section readout, theme switcher, and `2px` scroll progress bar (`guide-track`).
- **Shoulder Navigation Rail**: Sticky single-line chapter index highlighting the active section via scroll position, paired with compact SDK/test summary rows.
- **Bordered Specimen Plate**: Reusable `14px`-rounded container featuring a muted top header strip (`11px 16px`) and main body workspace (Repo Explorer, flat divider-separated 3-Layer Stack, Swatch Table, default-compact Widget Catalog, Lint Inspector) without nested inner card borders.
- **Interactive Severity Filter & Diff Panel**: Single-row pill tabs filtering 20 rules (`15 ERROR`, `5 WARNING`) across `All`, `ERROR`, and `WARNING` alongside color-coded `Avoid (flagged)` and `Prefer (compliant)` Dart snippets.

## Do's and Don'ts

### Do:
- **Do** keep narrative prose within `64–68ch` (`.prose-col` and `.changelog-row p`) even inside full-width technical plates.
- **Do** keep asset links in `website/index.html` prefixed with `/oss/flutter-blueprint/` so Vercel's rewrite (serving `/oss/flutter-blueprint` without a trailing slash) resolves CSS, JS, and icons reliably. Keep `url("fonts/...")` relative inside `styles.css`.
- **Do** synchronize interactive Light/Dark theme toggles with both the document tokens and Section 3 swatch previews.
- **Do** maintain minimum `>= 12px` (`0.75rem`) metadata labels, `>= 44×44px` mobile touch targets, and verified `>= 4.5:1` foreground contrast across default and `:hover` states.

### Don't:
- **Don't** place eyebrow/kicker tags above major headings, apply gradient fills to typography, or add side-border callout stripes.
- **Don't** render uniform icon-heading-text marketing card grids or substitute Unicode emojis for crisp inline SVG icons.
- **Don't** leak external CDN font requests or runtime analytics scripts into `website/`.
