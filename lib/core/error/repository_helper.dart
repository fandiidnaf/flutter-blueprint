import 'package:dart_either/dart_either.dart';
import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';

/// Executes a datasource/mapping [call], logs technical diagnostics via [logger],
/// and maps exceptions into [AppFailure] without exposing raw technical text.
Future<Either<AppFailure, T>> safeRepositoryCall<T>(
  Future<T> Function() call, {
  AppLogger? logger,
}) async {
  try {
    final result = await call();
    return Either<AppFailure, T>.right(result);
  } on NetworkException catch (error, stackTrace) {
    if (error.debugDetail != null || error.type == NetworkExceptionType.parse) {
      logger?.error(
        error.debugDetail ?? error.toString(),
        tag: 'DATA_PARSE',
        error: error.cause ?? error,
        stackTrace: stackTrace,
      );
    }
    return Either<AppFailure, T>.left(AppFailure.fromNetworkException(error));
  } on FormatException catch (error, stackTrace) {
    logger?.error(
      'FormatException during data parsing: ${error.message}',
      tag: 'DATA_PARSE',
      error: error,
      stackTrace: stackTrace,
    );
    return Either<AppFailure, T>.left(
      AppFailure.parse(debugDetail: error.message),
    );
  } catch (error, stackTrace) {
    logger?.error(
      'Unexpected repository failure',
      tag: 'REPO',
      error: error,
      stackTrace: stackTrace,
    );
    return Either<AppFailure, T>.left(const AppFailure.unexpected());
  }
}
