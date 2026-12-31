# `core/network`

Centralized Dio HTTP client, multi-host routing, auth headers, and API error extraction.

## Files & Responsibilities

- `api_client.dart`: `ApiClient` wrapping `Dio` with `get`, `post`, `put`, `patch`, `delete`, `postMultipart`, per-request `ApiHost` routing, `ApiTimeoutProfile` overrides, optional `NetworkErrorNotifier` forwarding, and exception normalization.
- `api_envelope.dart`: Shared parser for `{status, data, error_message}` JSON response envelopes (`ApiEnvelope.unwrap` / `unwrapMap` / `asMap`), enforced across datasources and core network helpers by `prefer_api_envelope`.
- `api_timeout_profile.dart`: Reusable per-request timeout profiles (`standard`, `payment`, `upload`).
- `request_extra_keys.dart`: Shared `RequestOptions.extra` constants (`apiHostExtraKey`, `callerStackExtraKey`, `apiTimeoutProfileExtraKey`, `suppressGlobalErrorToastExtraKey`).
- `dio_error_mapper.dart`: `extractApiErrorMessage` & `mapDioException` translating Dio responses into typed `NetworkException` (split timeout phases + `badCertificate`, server-first message priority).
- `interceptors/`: Modular core Dio interceptors (`BaseUrlInterceptor`, `AuthHeaderInterceptor`, `SessionErrorInterceptor`). See `lib/core/network/interceptors/README.md`.
- `logging/`: `NetworkLoggingInterceptor`, `CurlFormatter`, and `StackTraceCleaner` (borderless copy-friendly console blocks + always-on sanitized in-memory buffer capture). See `lib/core/network/logging/README.md`.
