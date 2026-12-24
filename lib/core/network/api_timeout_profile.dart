/// Reusable per-request timeout profiles aligned with mobile industry best
/// practices: fail fast on dead gateways while giving multipart uploads enough
/// send/receive headroom.
///
/// Global default (`standard`) uses `10s connect / 15s send / 30s receive`.
/// Mutations (`payment`) intentionally share a bounded `30s` receive window and
/// **must never** be auto-retried without an idempotency key.
enum ApiTimeoutProfile {
  /// Standard JSON read/write endpoints (`10s / 15s / 30s`).
  standard(
    connectTimeout: Duration(seconds: 10),
    sendTimeout: Duration(seconds: 15),
    receiveTimeout: Duration(seconds: 30),
  ),

  /// Critical mutation / checkout endpoints (`10s / 15s / 30s`, never auto-retry).
  payment(
    connectTimeout: Duration(seconds: 10),
    sendTimeout: Duration(seconds: 15),
    receiveTimeout: Duration(seconds: 30),
  ),

  /// Multipart image / document uploads (`15s / 45s / 45s`).
  upload(
    connectTimeout: Duration(seconds: 15),
    sendTimeout: Duration(seconds: 45),
    receiveTimeout: Duration(seconds: 45),
  );

  const ApiTimeoutProfile({
    required this.connectTimeout,
    required this.sendTimeout,
    required this.receiveTimeout,
  });

  final Duration connectTimeout;
  final Duration sendTimeout;
  final Duration receiveTimeout;
}
