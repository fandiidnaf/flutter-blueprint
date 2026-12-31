# Documentation Index — `flutter-blueprint`

Welcome to the engineering documentation for `flutter-blueprint`.

## Documentation Structure

1. **[AGENTS.md](../AGENTS.md)** — Quick operating contract, stack constraints, and verification commands.
2. **Engineering (`docs/engineering/`)**:
   - **[Architecture Guide](engineering/architecture.md)** — Lean 3-Layer Clean Architecture, DataSource/Repository error flow, DI (`get_it`), GoRouter, networking, flavors, and service abstractions.
   - **[Design System & i18n Guide](engineering/design-system.md)** — Material 3 `ColorScheme` (Light/Dark), `AppExtendedColors`, M3 spacing/radius/motion tokens, standardized overlays/snackbars, accessibility 4 pillars, Widget Previews, and `gen-l10n`.
   - **[Coding, Lint & Git Rules](engineering/rules.md)** — Naming, file modularization, `packages/app_lints` (`analysis_server_plugin`, 20 rules), dependency hygiene, and Git commits.
   - **[Pagination Guide](engineering/pagination.md)** — Zero-dependency `PagedQuery`, `PagedResult`, `AppPagingState`, `AppPagedListView`, and `SliverPagedFooter` (`prefer_app_paged_list_view`).
   - **[Testing & E2E Strategy](engineering/testing.md)** — Unit, Widget, accessibility gates, E2E (`integration_test/`), lint tests, and native testing standards.
   - **[Observability & Logging Guide](engineering/logging.md)** — `AppLogger`, `ILogBuffer` redaction, borderless printer, `AppBlocObserver`, `AppRouteObserver`, and `NetworkLoggingInterceptor`.
   - **[Platforms & Dependency Tooling](engineering/platforms.md)** — Android `newDsl`/`builtInKotlin` + security defaults, iOS SPM, and `tool/check_deps.sh`.
   - **[Native Interop (`jnigen` / `ffigen`)](engineering/native-interop.md)** — Architecture, folder layout, Kotlin/Swift bridge contracts, SPM/`UIScene` caveats, and native testing.
   - **[RBAC Pattern Guide](engineering/rbac.md)** — Opt-in declarative capability-based RBAC architecture (`AppRole`, `UserPermission`, `AccessControl`, `PermissionGate`, `RoutePermissionGuard`).
3. **Operations (`docs/operations/`)**:
   - **[Operations Overview](operations/README.md)** — Release, CI/CD, and template lifecycle guides.
   - **[New Project Checklist](operations/new-project-checklist.md)** — Step-by-step guide for creating a new app from this template.
   - **[Template Sync Guide](operations/template-sync.md)** — How to sync generalizable improvements from downstream projects back into `flutter-blueprint`.
4. **Project Templates**:
   - **[Contracts Template](contracts/README.md)** & **[API Endpoint Registry](contracts/api_endpoint_registry.md)** — API envelope, error codes, and code-verified endpoint mapping.
   - **[Features Template](features/README.md)** — Per-feature behavior & specifications placeholder.
   - **[Roadmap Template](planning/ROADMAP.md)** — Phased project roadmap template.
5. **[ADRs](../ADR/README.md)** — Architectural Decision Records explaining *why* key technical choices were made.
