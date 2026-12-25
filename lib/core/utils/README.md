# `core/utils`

Shared pure-Dart utilities for strict type-checked JSON parsing, formatting, and environment-gated logging.

## Files & Responsibilities

- `json_parser.dart`: `JsonParser` (`optionalString`, `optionalInt`, `optionalDouble`, `optionalBool`, `optionalMap`, `optionalList`, and `requireField`).
  - Returns `null` when a JSON key is missing or `null`.
  - Throws `NetworkException(type: NetworkExceptionType.parse, errorCode: 'DATA_FORMAT')` with `debugDetail` if the backend sends an incompatible type or if a required domain field is missing in `Model.toEntity()`.
- `app_logger.dart`: Compatibility barrel exporting `package:flutter_blueprint/core/logging/app_logger.dart`.
- `currency_formatter.dart`: `CurrencyFormatter` (`formatRupiah`, `formatRupiahBigInt`, `formatDigits`, `formatExpression`).
- `date_formatter.dart`: `DateFormatter.formatDateTime(...)` (locale-aware `en` / `id`) and `DateFormatter.formatIsoDate(...)` (`YYYY-MM-DD` query/filter helper).
- `email_validator.dart`: `EmailValidator.isValid(...)` validating RFC-bounded email addresses without catastrophic regex backtracking.
- `repaint_boundary_capture.dart`: `captureRepaintBoundaryPng(...)` exporting off-screen or card receipts cleanly to PNG bytes.
