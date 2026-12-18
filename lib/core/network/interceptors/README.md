# `core/network/interceptors`

Modular Dio interceptors for multi-host routing, authentication headers, and unauthorized session callbacks.

- `base_url_interceptor.dart`: Maps `RequestOptions.extra['api_host']` to `EnvConfig.baseUrlFor(host)`.
- `auth_header_interceptor.dart`: Attaches `X-App-ID`, `Accept`, `Authorization`, `X-User-ID`, `X-Tenant-ID`, and `X-Device-Session` headers from `EnvConfig` and `ISessionStore`.
- `session_error_interceptor.dart`: Invokes `onUnauthorized` when a `401` response is received.
