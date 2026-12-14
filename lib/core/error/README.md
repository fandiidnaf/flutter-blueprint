# `core/error`

Domain failure models, datasource exception contracts, and repository error mapping.

## Files & Responsibilities

- `network_exception.dart`: Typed exception (`NetworkExceptionType`) thrown by datasources or DTO parsing. Keeps user-safe text in `message` and internal field/type diagnostics in `debugDetail`.
- `app_failure.dart`: Pure-Dart `AppFailure` (`Equatable`) returned on `Left` of `Either<AppFailure, T>`, including `AppFailure.parse` (`DATA_FORMAT`), `displayCode`, and `toLocalizedMessage(AppLocalizations)`.
- `repository_helper.dart`: `safeRepositoryCall(..., logger: logger)` logs technical parse/unexpected diagnostics and maps exceptions into friendly `AppFailure` values without leaking raw Dart/Dio error strings.
