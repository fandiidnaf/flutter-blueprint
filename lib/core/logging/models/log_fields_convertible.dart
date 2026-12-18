/// Pure-Dart contract implemented by domain entities, failures, Bloc/Cubit
/// states, and events to expose named field-value pairs for readable logging.
abstract interface class LogFieldsConvertible {
  /// Ordered map of field names to current values.
  Map<String, Object?> toLogFields();
}
