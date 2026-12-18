# Observability & Logging Guide

Centralized, redacted, copy-friendly observability across Flutter UI events, GoRouter navigation, BLoC/Cubit state transitions, user interactions, HTTP networking, and unhandled crashes.

> **Decision Reference**: See [`ADR-0004`](../../ADR/0004-observability-and-logging.md).

---

## 1. Architecture Overview

```text
FlutterError / PlatformDispatcher ──┐
AppRouteObserver (GoRouter)        ──┼──▶ AppLogger (lib/core/logging/app_logger.dart)
AppBlocObserver (BLoC/Cubit)       ──┤       ├─ LogRedactor (recursive key masking)
AppUserActionTracker (UI controls) ──┤       ├─ LogPrinter (borderless copy-friendly console)
NetworkLoggingInterceptor (Dio)    ──┤       └─ InMemoryLogBuffer / ILogBuffer (ring buffer)
Repositories / Services            ──┘
```

### Core Locations
- `lib/core/config/logging_config.dart`: Flavor defaults & `--dart-define` overrides.
- `lib/core/logging/`:
  - `app_logger.dart` & `log_printer.dart`
  - `models/` (`AppLogLevel`, `LogEntry`, `LogFieldsConvertible`)
  - `buffer/` (`AppLogBuffer` / `ILogBuffer` / `InMemoryLogBuffer`, `LogRedactor`)
  - `observers/` (`AppBlocObserver`, `AppUserActionTracker`)
- `lib/core/network/logging/` (`NetworkLoggingInterceptor`, `CurlFormatter`, `StackTraceCleaner`)
- `lib/navigation/config/app_route_observer.dart`: `AppRouteObserver`

---

## 2. Flavor Defaults & `--dart-define` Flags

| Flavor | `enableConsoleLogs` | `minLevel` | `enableNetworkLogs` | `enableBlocLogs` | `enableRouteLogs` | `enableUserActionLogs` |
| --- | --- | --- | --- | --- | --- | --- |
| `dev` | `true` | `trace` | `true` | `true` | `true` | `true` |
| `staging` | `true` | `debug` | `true` | `true` | `true` | `true` |
| `prod` | `false` | `warning` | `false` | `false` | `false` | `false` |

Override any flag per run via `--dart-define` or `.config/<env>.json`:
- `ENABLE_CONSOLE_LOGS` (`bool`)
- `LOG_LEVEL` (`trace` | `debug` | `info` | `warning` | `error` | `fatal`)
- `LOG_USE_COLORS` (`bool`)
- `ENABLE_NETWORK_LOGS`, `ENABLE_BLOC_LOGS`, `ENABLE_ROUTE_LOGS`, `ENABLE_USER_ACTION_LOGS`, `ENABLE_RAW_LOG_EXPORT` (`bool`)

---

## 3. Usage Conventions for Developers & AI Agents

1. **Inject `AppLogger`, never `print` / `debugPrint` / `dart:developer`**:
   - Enforced by `avoid_raw_logging_calls` (`ERROR` in `app_lints`).
   - Use tagged loggers: `logger.withTag('FeatureRepository')` and structured `fields: { ... }`.
2. **Implement `LogFieldsConvertible` on Entities, States & Events**:
   - Enforced by `log_fields_convertible` (`ERROR` in `app_lints`).
   - Keep `toLogFields()` concise (IDs, status enums, counts, item lengths) and never put secrets/passwords in raw logs; `LogRedactor` also masks sensitive keys automatically (`authorization`, `token`, `password`, `pin`, `otp`, `secret`, etc.).
3. **Pass `callerStackExtraKey` cleanly from UI/Network calls when diagnosing API issues**:
   - `ApiClient` automatically captures `StackTrace.current` under `callerStackExtraKey` on requests so `NetworkLoggingInterceptor` highlights the calling repository/datasource line without noisy Dio frame clutter.
4. **Exporting Bug Reports (`ILogBuffer`)**:
   - Resolve `sl<ILogBuffer>()` in diagnostics/settings flows and call `buildDiagnosticReport()` to obtain a redacted plain-text report ready for support tickets or share sheets.
5. **Tracking Custom Interactive Events (`AppUserActionTracker`)**:
   - Core controls (`AppButton`, `SegmentedTabSwitch`) emit `user_action` breadcrumbs automatically; custom interactive triggers can call `AppUserActionTracker.record(...)`.
