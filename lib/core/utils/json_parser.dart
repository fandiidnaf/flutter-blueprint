import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';

/// Strict, type-checked JSON parsing helpers for nullable DTO Models and
/// Domain Entity invariant checks in `toEntity()`.
abstract final class JsonParser {
  static String? optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is String) return value;
    _throwParse(field: key, expected: 'String', actual: value);
  }

  static int? optionalInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is int) return value;
    if (value is num && value % 1 == 0) return value.toInt();
    _throwParse(field: key, expected: 'int', actual: value);
  }

  static double? optionalDouble(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is num) return value.toDouble();
    _throwParse(field: key, expected: 'double', actual: value);
  }

  static bool? optionalBool(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is bool) return value;
    _throwParse(field: key, expected: 'bool', actual: value);
  }

  static Map<String, dynamic>? optionalMap(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];
    if (value == null) return null;
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry<String, dynamic>(k.toString(), v));
    }
    _throwParse(field: key, expected: 'Map<String, dynamic>', actual: value);
  }

  static List<T>? optionalList<T>(
    Map<String, dynamic> json,
    String key,
    T Function(Object? item) mapper,
  ) {
    final value = json[key];
    if (value == null) return null;
    if (value is List) {
      return value.map(mapper).toList(growable: false);
    }
    _throwParse(field: key, expected: 'List', actual: value);
  }

  /// Enforces non-null (and optionally non-empty String) domain fields inside
  /// `Model.toEntity()`.
  static T requireField<T>(
    T? value, {
    required String field,
    bool allowEmptyString = false,
  }) {
    if (value == null) {
      throw NetworkException(
        type: NetworkExceptionType.parse,
        errorCode: AppFailure.dataFormatCode,
        debugDetail: 'Missing required domain field "$field".',
      );
    }
    if (!allowEmptyString && value is String && value.trim().isEmpty) {
      throw NetworkException(
        type: NetworkExceptionType.parse,
        errorCode: AppFailure.dataFormatCode,
        debugDetail: 'Required domain field "$field" must not be empty.',
      );
    }
    return value;
  }

  static Never _throwParse({
    required String field,
    required String expected,
    required Object actual,
  }) {
    throw NetworkException(
      type: NetworkExceptionType.parse,
      errorCode: AppFailure.dataFormatCode,
      debugDetail:
          'Schema mismatch on field "$field": expected $expected, got ${actual.runtimeType}.',
    );
  }
}
