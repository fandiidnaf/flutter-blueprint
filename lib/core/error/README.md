# `core/error`

Domain failure models, datasource exception contracts, and repository error mapping.

## Files & Responsibilities

- `network_exception.dart`: Typed exception (`NetworkExceptionType`: `noConnection`, `connectionTimeout`, `sendTimeout`, `receiveTimeout`, `badCertificate`, `unauthorized`, `forbidden`, `notFound`, `validation`, `server`, `cancelled`, `parse`, `unknown`) thrown by datasources or DTO parsing.
- `app_failure.dart`: Pure-Dart `AppFailure` (`Equatable`, `LogFieldsConvertible`) returned on `Left` of `Either<AppFailure, T>`, with `isClientNetworkIssue`, `isTimeout`, `AppFailure.parse` (`DATA_FORMAT`), `displayCode`, and server-first `toLocalizedMessage(AppLocalizations)`.
- `network_error_notifier.dart`: Singleton deduplicated broadcast stream surfacing unguarded or background network failures to the root `BlueprintApp` toast listener.
- `repository_helper.dart`: `safeRepositoryCall(..., logger: logger)` logs technical parse/unexpected diagnostics and maps exceptions into friendly `AppFailure` values without leaking raw Dart/Dio error strings.
