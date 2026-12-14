# `core/network`

Centralized Dio HTTP client, multi-host routing, auth headers, and API error extraction.

## Files & Responsibilities

- `api_client.dart`: `ApiClient` wrapping `Dio` with `get`, `post`, `put`, `patch`, `delete`, per-request `ApiHost` routing, and exception normalization.
- `api_interceptors.dart`:
  - `BaseUrlInterceptor`: Sets `options.baseUrl` from `ApiHost`.
  - `AuthHeaderInterceptor`: Injects `X-App-ID`, `Authorization` (`Bearer`), `X-User-ID`, `X-Tenant-ID`, `X-Device-Session`.
  - `SessionErrorInterceptor`: Notifies `onUnauthorized` on HTTP `401`.
  - `SafeLoggingInterceptor`: Logs method/URI/status in non-prod builds without leaking tokens.
  - `extractApiErrorMessage` & `mapDioException`: Reads backend `error_message` / `message` / `msg` / `error` keys without leaking technical Dio error strings.
