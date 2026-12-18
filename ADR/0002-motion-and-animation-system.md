# ADR-0002: Motion & Animation System

- **Status**: Accepted
- **Date**: 2026-12-14

## Context

Applications feel static without micro-interactions, yet excessive or slow animations degrade responsiveness and accessibility. We need clear architectural rules that keep UI transitions snappy, deterministic in widget tests, and compliant with reduced-motion preferences.

## Decisions

1. **Snappy & Functional Material 3 Motion (`AppMotion`)**:
   - Standardize motion durations (`fast` 100ms, `medium` 200ms, `slow` 300ms, `emphasis` 400ms) and Material 3 easing curves (`standard`, `emphasizedDecelerate`, `emphasizedAccelerate`, `decelerate`, `accelerate`, `pop`) in `lib/core/theme/app_motion.dart`.
   - Keep micro-interactions and state swaps within `100–250ms` and route/modal transitions `<= 300ms`.
2. **Built-in Flutter Primitives First (Zero Extra Runtime Dependencies)**:
   - Implement shared, reduced-motion-aware primitives (`AppAnimatedSwitcher`, `AppAnimatedPress`, `AppAnimatedEntrance`, `AppAnimatedCounter`, `AppAnimatedChevron`) and `AppPageTransitions` (`adaptive`, `fadeThrough`, `slideFade`) using Flutter's built-in animation APIs (`MaterialPage` + `PageTransitionsTheme` giving Cupertino swipe-back + parallax on iOS/macOS and Predictive Back on Android).
   - Avoid external heavy animation runtime packages so UI components inherit Light/Dark Material 3 theme tokens directly without asset padding issues.
3. **Rational Scope & Anti-Lag Guardrails**:
   - **Animate**: Route push/pop transitions (`AppPageTransitions.adaptive` for detail pushes, `fadeThrough` for flow/tab transitions), navigation bar indicator/icon feedback, loading/empty/error/data state swaps, segmented pill/expandable controls, numeric counter changes, and capped initial list entrances (`maxStaggerIndex = 4`).
   - **Keep Static**: Rapid consecutive input taps and list items scrolled past the initial viewport.
4. **Reduced Motion Accessibility Compliance**:
   - Every `AppMotion` helper, `AppTheme.pageTransitionsTheme`, and core motion widget respects `MediaQuery.disableAnimationsOf(context)`, collapsing durations to `Duration.zero` and skipping spatial translations/scales automatically while keeping iOS interactive edge-swipe back functional.
5. **Custom Lint Enforcement (`motion_tokens`)**:
   - Enforce `AppMotion.*` token usage via `motion_tokens` (`WARNING`) in `packages/app_lints`, flagging hardcoded motion `Duration(...)` and `Curves.*` / `Cubic(...)` literals inside `lib/features/**` and `lib/navigation/**`.

## Consequences

- **Positive**: Consistent, responsive UX across all features; zero extra package weight; deterministic `tester.pumpAndSettle()` in widget tests; full TalkBack/VoiceOver reduced-motion support.
- **Trade-offs**: Engineers must import `AppMotion` tokens and shared core motion primitives rather than writing ad-hoc `Duration(milliseconds: ...)` or `Curves.*` in feature widgets.
