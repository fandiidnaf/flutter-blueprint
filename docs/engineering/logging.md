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

Actual compile-time defaults come from `EnvConfig` (`lib/core/config/env_config.dart`) and `LoggingConfig` (`lib/core/config/logging_config.dart`):

| Config Field | `--dart-define` Key | `dev` | `staging` | `prod` |
| --- | --- | --- | --- | --- |
| `enableLogging` | `ENABLE_LOGGING` (`bool`) | `true` | `true` | `false` |
| `output` | `LOG_OUTPUT` (`console` \| `developer` \| `both`) | `console` | `console` | `console` |
| `useColor` | `LOG_COLOR` (`bool`) | `true` | `true` | `false` |
| `netMode` | `NET_LOG_MODE` (`off` \| `summary` \| `smallBodies` \| `full`) | `full` | `smallBodies` | `off` |
| `redactConsole` | `NET_LOG_REDACT` (`bool`) | `true` | `true` | `true` |
| `printCurl` | `NET_LOG_CURL` (`bool`) | `true` | `true` | `false` |
| `bodyLimitBytes` | `NET_LOG_BODY_LIMIT_BYTES` (`int`) | `16384` | `8192` | `2048` |
| `slowMs` | `NET_LOG_SLOW_MS` (`int`) | `800` | `800` | `1000` |

When `ENABLE_LOGGING` is `false` (default in `prod`), `netMode` is forced to `NetLogMode.off` for console output while `InMemoryLogBuffer` still records redacted entries.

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
