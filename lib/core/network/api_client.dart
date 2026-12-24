import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/config/api_host.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/network/dio_error_mapper.dart';
import 'package:flutter_blueprint/core/network/interceptors/auth_header_interceptor.dart';
import 'package:flutter_blueprint/core/network/interceptors/base_url_interceptor.dart';
import 'package:flutter_blueprint/core/network/interceptors/session_error_interceptor.dart';
import 'package:flutter_blueprint/core/network/logging/network_logging_interceptor.dart';
import 'package:flutter_blueprint/core/network/request_extra_keys.dart';
import 'package:flutter_blueprint/core/storage/session/session_store.dart';

/// Centralized HTTP client wrapping [Dio] with multi-host routing and error mapping.
class ApiClient {
  ApiClient({
    required EnvConfig envConfig,
    required ISessionStore sessionStore,
    required AppLogger logger,
    required void Function() onUnauthorized,
    Dio? dio,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: envConfig.baseUrlFor(ApiHost.main),
               connectTimeout: const Duration(seconds: 15),
               sendTimeout: const Duration(seconds: 30),
               receiveTimeout: const Duration(seconds: 45),
             ),
           ) {
    _dio.interceptors.addAll(<Interceptor>[
      BaseUrlInterceptor(envConfig: envConfig),
      AuthHeaderInterceptor(envConfig: envConfig, sessionStore: sessionStore),
      NetworkLoggingInterceptor(
        logger: logger,
        config: envConfig.logging,
        consoleLoggingEnabled: envConfig.enableLogging,
      ),
      SessionErrorInterceptor(onUnauthorized: onUnauthorized),
    ]);
  }

  final Dio _dio;

  /// Exposed for adapter customization in tests.
  Dio get rawDio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    ApiHost host = ApiHost.main,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _execute(
      () => _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: _withHost(options, host),
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    ApiHost host = ApiHost.main,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    Map<String, String>? headers,
  }) {
    return _execute(
      () => _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _withHost(options, host, headers),
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    ApiHost host = ApiHost.main,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _execute(
      () => _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _withHost(options, host),
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> patch<T>(
    String path, {
    ApiHost host = ApiHost.main,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _execute(
      () => _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _withHost(options, host),
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> delete<T>(
    String path, {
    ApiHost host = ApiHost.main,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _execute(
      () => _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _withHost(options, host),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Uploads a single file as `multipart/form-data` with additional fields.
  Future<Response<dynamic>> postMultipart(
    String path, {
    ApiHost host = ApiHost.assets,
    required Map<String, dynamic> fields,
    required String fileField,
    required String filePath,
    String? filename,
  }) async {
    final callerStack = StackTrace.current;
    final form = FormData.fromMap(<String, dynamic>{
      ...fields,
      fileField: await MultipartFile.fromFile(filePath, filename: filename),
    });
    return _execute(
      () => _dio.post<dynamic>(
        path,
        data: form,
        options: _withHost(null, host, null, callerStack),
      ),
    );
  }

  Options _withHost(
    Options? options,
    ApiHost host, [
    Map<String, String>? headers,
    StackTrace? callerStack,
  ]) {
    final resolved = options ?? Options();
    final extra = Map<String, dynamic>.from(
      resolved.extra ?? const <String, dynamic>{},
    );
    extra[apiHostExtraKey] = host;
    extra[callerStackExtraKey] ??= callerStack ?? StackTrace.current;
    final mergedHeaders = headers == null
        ? null
        : <String, dynamic>{...?resolved.headers, ...headers};
    return resolved.copyWith(extra: extra, headers: mergedHeaders);
  }

  Future<Response<T>> _execute<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw mapDioException(error);
    } on NetworkException {
      rethrow;
    } catch (error) {
      throw NetworkException(
        type: NetworkExceptionType.unknown,
        message: error.toString(),
        cause: error,
      );
    }
  }
}
