# `navigation`

Centralized, modular `GoRouter` routing using typed `AppRoute` descriptors, an adaptive `StatefulShellRoute` (`MainShellPage`), per-feature route contracts, and session-aware redirects.

All file, class, enum, and route identifiers follow English naming (`home`, `example`, `settings`), while localized labels live in `lib/l10n/*.arb`.

## Structure

```text
lib/navigation/
├─ app_router.dart                 # Master GoRouter instance (initial: /home), shell & redirects
├─ config/                         # Core router contracts, auth guard & transitions
│  ├─ app_route.dart               # AppRoute (name + path) & NavigationContextExt
│  ├─ app_route_observer.dart      # AppRouteObserver forwarding push/pop/replace to AppLogger
│  ├─ auth_session_notifier.dart   # ChangeNotifier driving GoRouter.refreshListenable
│  └─ app_page_transitions.dart    # GoRouter transition builders (adaptive, slideFade, fadeThrough)
├─ shell/                          # 3-tab adaptive shell (page, tab enum, bottom bar, rail)
│  ├─ main_shell_page.dart         # ResponsiveBuilder coordinator + PopScope exit confirmation on Home tab
│  ├─ main_shell_tab.dart          # MainShellTab enum, active/inactive SVGs, role visibility hook
│  ├─ app_bottom_navigation_bar.dart # Bottom navbar for compact screens
│  └─ app_navigation_rail.dart     # Scrollable collapsed (medium) / extended (expanded) rail
└─ routes/                         # Per-feature route contracts & GoRoute lists
   ├─ home_routes.dart             # HomeRoutes + buildHomeRoutes (/home)
   ├─ example_routes.dart          # ExampleRoutes + exampleRoutes (/example)
   └─ settings_routes.dart         # SettingsRoutes + settingsRoutes (/settings)
```

## Best Practices & Rules

- **Always navigate via `<Feature>Routes.<action>(context)`** (or `context.goRoute` / `context.pushRoute`) instead of raw `context.go('/...')` strings.
- **Unique `name` required**: Every `AppRoute.name` across the entire `GoRouter` tree must be unique (`test/navigation/app_router_test.dart` asserts this automatically).
- **`go` vs `push`**: Use `goRoute` (`goNamed`) for switching tabs or replacing flow roots; use `pushRoute` (`pushNamed`) for stacked screens with back navigation.
- **Pass primitive IDs** via `pathParameters` (`/:id`) and `queryParameters` (`?tab=...`) instead of cross-feature domain entities.
