# `core/network`

Centralized Dio HTTP client, multi-host routing, auth headers, and API error extraction.

## Files & Responsibilities

- `api_client.dart`: `ApiClient` wrapping `Dio` with `get`, `post`, `put`, `patch`, `delete`, `postMultipart` (single-file multipart upload), per-request `ApiHost` routing, optional per-request headers, and exception normalization.
- `request_extra_keys.dart`: Shared `RequestOptions.extra` constants (`apiHostExtraKey`, `callerStackExtraKey`).
- `dio_error_mapper.dart`: `extractApiErrorMessage` & `mapDioException` translating Dio responses (`error_message` / `message` / `msg` / `error`) into typed `NetworkException` without leaking raw transport strings.
- `interceptors/`: Modular core Dio interceptors (`BaseUrlInterceptor`, `AuthHeaderInterceptor`, `SessionErrorInterceptor`). See `lib/core/network/interceptors/README.md`.
- `logging/`: `NetworkLoggingInterceptor`, `CurlFormatter`, and `StackTraceCleaner` (borderless copy-friendly console blocks + always-on sanitized in-memory buffer capture). See `lib/core/network/logging/README.md`.
