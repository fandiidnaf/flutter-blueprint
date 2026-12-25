# ADR-0004: Structured Observability, Redacted Log Buffer & Developer Logging

- **Status**: Accepted
- **Date**: 2026-12-18

## Context

Feature development, QA debugging, and API troubleshooting all benefit from readable runtime logs across navigation, state management, user actions, HTTP traffic, and uncaught crashes. However:

1. `debugPrint` / `print` calls scattered across features create unstructured noise, can leak sensitive credentials (`Authorization`, tokens, passwords, PINs) in non-dev logs, and break clean architecture boundaries.
2. Bordered ASCII log boxes wrap awkwardly across narrow terminal panes and include box characters when engineers copy JSON payloads or cURL commands.
3. QA and support teams on `staging` or `prod` builds cannot attach an IDE console, yet still need a safe, redacted diagnostic report when capturing bug reports.

## Decisions

1. **Centralized Observability Pipeline (`lib/core/logging/`)**:
   - Introduce `AppLogger`, `AppLogLevel` (`trace`, `debug`, `info`, `warning`, `error`, `fatal`), and `LoggingConfig` resolved from `EnvConfig`.
   - Maintain a legacy barrel `lib/core/utils/app_logger.dart` re-exporting `lib/core/logging/app_logger.dart` for import stability while organizing internal components cleanly (`models/`, `buffer/`, `observers/`).
   - Provide `ILogBuffer` / `InMemoryLogBuffer` backed by a bounded ring buffer (`maxEntries: 500`, `exportRawBodies: false` by default) exposed via `sl<ILogBuffer>()` to generate sanitized support/bug-report snapshots (`buildDiagnosticReport()`).
2. **Defense-in-Depth Redaction (`LogRedactor`)**:
   - Redact sensitive keys recursively across maps/lists/headers (`authorization`, `access_token`, `refresh_token`, `password`, `pin`, `otp`, `secret`, `token`, etc.) before writing to console OR storing in the ring buffer.
   - `enableLogging` defaults to `true` in `dev`/`staging` and `false` in `prod` (`EnvConfig.fromEnvironment`, overridable via `--dart-define=ENABLE_LOGGING=...`). `LoggingConfig` defaults (`devDefaults`, `stagingDefaults`, `prodDefaults`) are overridable via `LOG_OUTPUT`, `LOG_COLOR`, `NET_LOG_MODE`, `NET_LOG_REDACT`, `NET_LOG_CURL`, `NET_LOG_BODY_LIMIT_BYTES`, and `NET_LOG_SLOW_MS`.
3. **Copy-Friendly Borderless Console Formatting (`LogPrinter`)**:
   - Output clean, scannable multi-line blocks with ISO timestamps, level badges, tags, redacted structured fields, stack traces, and indented raw JSON / copy-ready `curl` snippets without ASCII box borders.
   - Colorize output optionally in ANSI-capable local consoles (`useColors` defaults `true` on Android/Linux/macOS desktop debug consoles, `false` on iOS/Xcode console where raw ESC sequences leak).
4. **Automatic Layer Observers & Semantic Entity Diffs**:
   - **`AppRouteObserver`** (`lib/navigation/config/app_route_observer.dart`): Logs `push`, `pop`, `replace`, `remove` transitions across `GoRouter`.
   - **`AppBlocObserver`** (`lib/core/logging/observers/app_bloc_observer.dart`): Attached globally in `bootstrapApp`; logs events, compact per-field state transition diffs, and uncaught Bloc errors cleanly.
   - **`LogFieldsConvertible`** (`lib/core/logging/models/log_fields_convertible.dart`): Every `Equatable` domain entity, BLoC/Cubit state/event, and `AppFailure` implements `toLogFields()`, giving `AppBlocObserver` and `AppLogger` structured key-value telemetry without leaking sensitive values or falling back to noisy `toString()`.
   - **`AppUserActionTracker`** (`lib/core/logging/observers/app_user_action_tracker.dart`): Records interactive user actions (`button_tap`, `tab_selected`) from core controls (`AppButton`, `SegmentedTabSwitch`).
   - **`NetworkLoggingInterceptor`** + **`CurlFormatter`** + **`StackTraceCleaner`** (`lib/core/network/logging/`): Logs HTTP requests, cleaned call-site breadcrumbs (`callerStackExtraKey`), redacted responses/errors, timing, and copyable cURL snippets.
   - **Global Error Hooks**: `bootstrapApp` installs `FlutterError.onError` and `PlatformDispatcher.instance.onError` forwarding uncaught UI and async exceptions to `AppLogger.fatal`.
5. **Custom Lint Enforcement (`packages/app_lints`)**:
   - **`avoid_raw_logging_calls` (`ERROR`)**: Blocks `print(...)`, `debugPrint(...)`, `debugPrintSynchronously(...)`, `debugPrintStack(...)`, `debugPrintThrottled(...)`, and `import 'dart:developer'` outside `lib/core/logging/`.
   - **`log_fields_convertible` (`ERROR`)**: Requires every `Equatable` domain entity (`lib/features/*/domain/entity/**`) and BLoC/Cubit state/event (`presentation/{bloc,cubit}/**/*_{state,event}.dart`) to implement `LogFieldsConvertible`.

## Consequences

- **Positive**: Uniform, redacted, high-signal logs across all layers; instant copy-paste of JSON and cURL commands; in-memory diagnostic report ready for QA bug reporting; strict compile-time enforcement via `app_lints`.
- **Trade-offs**: Every new domain entity and BLoC state/event must implement `toLogFields()`; core interactive widgets and repositories accept/use structured logging collaborators.
