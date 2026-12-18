# `core/logging`

Centralized, copy-friendly logging, in-memory diagnostic ring buffer, and user-journey observers (`BlocObserver`, UI tap tracker).

## Structure

- `app_logger.dart`: `AppLogger` — unified logger (`verbose`, `debug`, `info`, `warning`, `error`, `fatal`, `nav`, `action`, `bloc`, `recordNetworkBlock`). Always records sanitized entries into `ILogBuffer` (even in release mode), while console printing is gated by `EnvConfig.enableLogging`.
- `log_printer.dart`: `LogPrinter` — emits chunked line-by-line output via `debugPrint` by default (`LOG_OUTPUT=console|developer|both`) so logs appear reliably in `flutter run` CLI, IDE consoles, and Android `logcat`, using borderless horizontal dividers and optional ANSI colors (`LOG_COLOR`).
- `models/`:
  - `log_level.dart`: `AppLogLevel` and `AppLogCategory`.
  - `log_entry.dart`: `AppLogEntry` immutable record with route context and plain-text formatter.
  - `log_fields_convertible.dart`: Pure-Dart `LogFieldsConvertible` contract (`toLogFields()`) used by `AppFailure`, domain entities, Bloc/Cubit states, and events for readable named-field logging.
- `buffer/`:
  - `app_log_buffer.dart`: `ILogBuffer` and `InMemoryLogBuffer` (`1000` FIFO ring entries + `100` pinned critical events preserved across long sessions + `buildDiagnosticReport()`).
  - `log_redactor.dart`: `LogRedactor` masking sensitive headers (`Authorization`, `X-Access-Token`, `X-Device-Session`, cookies) and recursive JSON body keys (`password`, `pin`, `otp`, `token`, `idcard`, etc.).
- `observers/`:
  - `app_bloc_observer.dart`: Global `BlocObserver` tracking `onEvent`, concise `onChange`, and `onError`.
  - `app_user_action_tracker.dart`: Release-safe hook bound in `registerCoreModule` so shared interactive core widgets (`AppButton`, `SegmentedTabSwitch`) record user taps without importing `get_it`.
