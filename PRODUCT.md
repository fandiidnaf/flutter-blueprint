# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Stack

Static HTML, CSS, and Vanilla JS inside `website/` hosted on GitHub Pages (zero Node/npm build step so the Flutter template repository stays clean).

## Users

Flutter engineers, tech leads, and AI coding agents evaluating or bootstrapping production-ready Flutter applications from `flutter-blueprint` on GitHub.

## Product Purpose

Provide a clear, end-to-end interactive documentation website for `flutter-blueprint` that explains the repository from first setup (`./init.zsh`) through project structure, Lean 3-Layer Clean Architecture, Material 3 native design tokens, 20 custom `app_lints` static analyzer rules, multi-flavor execution, testing gates, and the AI agent skill/sync lifecycle.

## Positioning

Unlike bare Flutter starter repos, `flutter-blueprint` pairs zero-codegen Lean 3-Layer Clean Architecture with a native Dart `analysis_server_plugin` (`app_lints`) and AI operating contracts (`AGENTS.md` + `.agent/skills/`), all grounded in real runnable code and automated tests.

## Operating Context

Developers read this site in desktop or mobile browsers alongside their IDE or terminal when deciding whether to click "Use this template" on GitHub, onboarding onto a project built with it, or syncing core improvements back from downstream apps.

## Capabilities and Constraints

- Hosted statically from `website/` via GitHub Actions (`actions/upload-pages-artifact@v5` + `actions/deploy-pages@v5`).
- Full English copy matching the public GitHub repository (`README.md`, `AGENTS.md`, `docs/`, `ADR/`).
- Every file path, lint rule, dependency, flavor, and test command shown on the site must match the actual repository verbatim.

## Brand Commitments

- Name: `flutter-blueprint` (`flutter_blueprint` package, `app_lints` plugin, `App*` reusable widget prefix).
- License: MIT (`fandiidnaf`).

## Evidence on Hand

- Real project tree (`lib/`, `packages/app_lints/`, `test/`, `integration_test/`, `docs/`, `ADR/`, `.agent/skills/`, `.config/`).
- Verified CI & lint counts: `app_lints` (`20` rules: `15` `ERROR`, `5` `WARNING`; `31` tests), root suite (`120` unit/widget/a11y tests).

## Product Principles

1. Comprehension and wayfinding first: readers can jump directly to any architectural layer, lint rule, or setup command.
2. Prove with real code and paths, never generic filler.
3. Zero runtime clutter: keep the website fast, keyboard-accessible, and self-contained without Node/npm dependencies.

## Accessibility & Inclusion

WCAG AA contrast (>= 4.5:1 body text, >= 3:1 large text), keyboard navigation, visible focus states, semantic landmarks, and reduced-motion respect (`prefers-reduced-motion`).
