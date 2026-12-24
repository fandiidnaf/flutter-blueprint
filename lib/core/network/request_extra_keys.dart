/// Request `options.extra` key used to route a request to a specific `ApiHost`.
const String apiHostExtraKey = 'api_host';

/// Request `options.extra` key capturing the synchronous caller [StackTrace]
/// before Dio schedules its async interceptor pipeline.
const String callerStackExtraKey = 'caller_stack';

/// Request `options.extra` key selecting an [ApiTimeoutProfile].
const String apiTimeoutProfileExtraKey = 'api_timeout_profile';

/// Request `options.extra` key suppressing root error-toast forwarding when a
/// feature handles the failure inline.
const String suppressGlobalErrorToastExtraKey = 'suppress_global_error_toast';
