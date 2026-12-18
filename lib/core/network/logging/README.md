# `core/network/logging`

HTTP observability pipeline capturing sanitized diagnostics into `ILogBuffer` and borderless copy-friendly blocks into the console.

- `network_logging_interceptor.dart`: Logs request, response, and error sections (`ENDPOINT`, `REASON`, `CALLER ORIGIN`, `REQ/RES HEADERS`, `REQ/RES BODY`, `CURL`).
- `curl_formatter.dart`: Emits redacted single-line `curl` reproduction commands.
- `stack_trace_cleaner.dart`: Strips framework/Dio frames so HTTP error blocks pinpoint exact `lib/` callers.
