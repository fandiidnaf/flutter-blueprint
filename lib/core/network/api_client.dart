import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/config/api_host.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/network/api_interceptors.dart';
import 'package:flutter_blueprint/core/storage/session_store.dart';
import 'package:flutter_blueprint/core/utils/app_logger.dart';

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
      SessionErrorInterceptor(onUnauthorized: onUnauthorized),
      if (envConfig.enableLogging) SafeLoggingInterceptor(logger: logger),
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
  }) {
    return _execute(
      () => _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _withHost(options, host),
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

  Options _withHost(Options? options, ApiHost host) {
    final resolved = options ?? Options();
    final extra = Map<String, dynamic>.from(
      resolved.extra ?? const <String, dynamic>{},
    );
    extra[apiHostExtraKey] = host;
    return resolved.copyWith(extra: extra);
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
