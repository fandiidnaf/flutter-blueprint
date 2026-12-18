/// Request `options.extra` key used to route a request to a specific `ApiHost`.
const String apiHostExtraKey = 'api_host';

/// Request `options.extra` key capturing the synchronous caller [StackTrace]
/// before Dio schedules its async interceptor pipeline.
const String callerStackExtraKey = 'caller_stack';
