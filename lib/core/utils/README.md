# `core/utils`

Shared pure-Dart utilities for strict type-checked JSON parsing, formatting, and environment-gated logging.

## Files & Responsibilities

- `json_parser.dart`: `JsonParser` (`optionalString`, `optionalInt`, `optionalDouble`, `optionalBool`, `optionalMap`, `optionalList`, and `requireField`).
  - Returns `null` when a JSON key is missing or `null`.
  - Throws `NetworkException(type: NetworkExceptionType.parse, errorCode: 'DATA_FORMAT')` with `debugDetail` if the backend sends an incompatible type or if a required domain field is missing in `Model.toEntity()`.
- `app_logger.dart`: `AppLogger` wrapping `dart:developer` `log()`, enabled only when `EnvConfig.enableLogging` is `true`.
- `currency_formatter.dart`: `CurrencyFormatter` (`formatRupiah`, `formatRupiahBigInt`, `formatDigits`, `formatExpression`).
- `date_formatter.dart`: `DateFormatter.formatDateTime(...)` formatting timestamps according to the active locale (`en` / `id`).
