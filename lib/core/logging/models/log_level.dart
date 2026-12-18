/// Severity level for application logs.
enum AppLogLevel {
  verbose(0, 'VERBOSE'),
  debug(1, 'DEBUG'),
  info(2, 'INFO'),
  warning(3, 'WARNING'),
  error(4, 'ERROR'),
  fatal(5, 'FATAL');

  const AppLogLevel(this.severity, this.label);

  final int severity;
  final String label;
}

/// Functional category for structured user-journey and diagnostic log entries.
enum AppLogCategory {
  nav('NAV'),
  action('ACTION'),
  bloc('BLOC'),
  httpReq('HTTP_REQ'),
  httpResp('HTTP_RESP'),
  error('ERROR'),
  lifecycle('LIFECYCLE'),
  general('APP');

  const AppLogCategory(this.label);

  final String label;
}
