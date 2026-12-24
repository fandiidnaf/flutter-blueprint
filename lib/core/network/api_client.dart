import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/config/api_host.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/error/network_error_notifier.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/network/api_timeout_profile.dart';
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
    this._errorNotifier,
    Dio? dio,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: envConfig.baseUrlFor(ApiHost.main),
               connectTimeout: ApiTimeoutProfile.standard.connectTimeout,
               sendTimeout: ApiTimeoutProfile.standard.sendTimeout,
               receiveTimeout: ApiTimeoutProfile.standard.receiveTimeout,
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
  final NetworkErrorNotifier? _errorNotifier;

  /// Exposed for adapter customization in tests.
  Dio get rawDio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    ApiHost host = ApiHost.main,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ApiTimeoutProfile timeoutProfile = ApiTimeoutProfile.standard,
    bool suppressGlobalErrorToast = false,
  }) {
    final resolved = _withHost(
      options,
      host,
      timeoutProfile: timeoutProfile,
      suppressGlobalErrorToast: suppressGlobalErrorToast,
    );
    return _execute(
      () => _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: resolved,
        cancelToken: cancelToken,
      ),
      suppressGlobalErrorToast: suppressGlobalErrorToast,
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
    ApiTimeoutProfile timeoutProfile = ApiTimeoutProfile.standard,
    bool suppressGlobalErrorToast = false,
  }) {
    final resolved = _withHost(
      options,
      host,
      headers: headers,
      timeoutProfile: timeoutProfile,
      suppressGlobalErrorToast: suppressGlobalErrorToast,
    );
    return _execute(
      () => _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: resolved,
        cancelToken: cancelToken,
      ),
      suppressGlobalErrorToast: suppressGlobalErrorToast,
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    ApiHost host = ApiHost.main,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ApiTimeoutProfile timeoutProfile = ApiTimeoutProfile.standard,
    bool suppressGlobalErrorToast = false,
  }) {
    final resolved = _withHost(
      options,
      host,
      timeoutProfile: timeoutProfile,
      suppressGlobalErrorToast: suppressGlobalErrorToast,
    );
    return _execute(
      () => _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: resolved,
        cancelToken: cancelToken,
      ),
      suppressGlobalErrorToast: suppressGlobalErrorToast,
    );
  }

  Future<Response<T>> patch<T>(
    String path, {
    ApiHost host = ApiHost.main,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ApiTimeoutProfile timeoutProfile = ApiTimeoutProfile.standard,
    bool suppressGlobalErrorToast = false,
  }) {
    final resolved = _withHost(
      options,
      host,
      timeoutProfile: timeoutProfile,
      suppressGlobalErrorToast: suppressGlobalErrorToast,
    );
    return _execute(
      () => _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: resolved,
        cancelToken: cancelToken,
      ),
      suppressGlobalErrorToast: suppressGlobalErrorToast,
    );
  }

  Future<Response<T>> delete<T>(
    String path, {
    ApiHost host = ApiHost.main,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ApiTimeoutProfile timeoutProfile = ApiTimeoutProfile.standard,
    bool suppressGlobalErrorToast = false,
  }) {
    final resolved = _withHost(
      options,
      host,
      timeoutProfile: timeoutProfile,
      suppressGlobalErrorToast: suppressGlobalErrorToast,
    );
    return _execute(
      () => _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: resolved,
        cancelToken: cancelToken,
      ),
      suppressGlobalErrorToast: suppressGlobalErrorToast,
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
    ApiTimeoutProfile timeoutProfile = ApiTimeoutProfile.upload,
    bool suppressGlobalErrorToast = false,
  }) async {
    final callerStack = StackTrace.current;
    final form = FormData.fromMap(<String, dynamic>{
      ...fields,
      fileField: await MultipartFile.fromFile(filePath, filename: filename),
    });
    final resolved = _withHost(
      null,
      host,
      callerStack: callerStack,
      timeoutProfile: timeoutProfile,
      suppressGlobalErrorToast: suppressGlobalErrorToast,
    );
    return _execute(
      () => _dio.post<dynamic>(path, data: form, options: resolved),
      suppressGlobalErrorToast: suppressGlobalErrorToast,
    );
  }

  Options _withHost(
    Options? options,
    ApiHost host, {
    Map<String, String>? headers,
    StackTrace? callerStack,
    ApiTimeoutProfile timeoutProfile = ApiTimeoutProfile.standard,
    bool suppressGlobalErrorToast = false,
  }) {
    final resolved = options ?? Options();
    final extra = Map<String, dynamic>.from(
      resolved.extra ?? const <String, dynamic>{},
    );
    extra[apiHostExtraKey] = host;
    extra[callerStackExtraKey] ??= callerStack ?? StackTrace.current;
    extra[apiTimeoutProfileExtraKey] = timeoutProfile;
    if (suppressGlobalErrorToast) {
      extra[suppressGlobalErrorToastExtraKey] = true;
    }
    final mergedHeaders = headers == null
        ? null
        : <String, dynamic>{...?resolved.headers, ...headers};
    return resolved.copyWith(
      extra: extra,
      headers: mergedHeaders,
      sendTimeout: resolved.sendTimeout ?? timeoutProfile.sendTimeout,
      receiveTimeout:
          resolved.receiveTimeout ?? timeoutProfile.receiveTimeout,
    );
  }

  Future<Response<T>> _execute<T>(
    Future<Response<T>> Function() request, {
    bool suppressGlobalErrorToast = false,
  }) async {
    try {
      return await request();
    } on DioException catch (error) {
      final mapped = mapDioException(error);
      final shouldSuppress =
          suppressGlobalErrorToast ||
          error.requestOptions.extra[suppressGlobalErrorToastExtraKey] ==
              true ||
          mapped.type == NetworkExceptionType.cancelled ||
          mapped.type == NetworkExceptionType.unauthorized;
      if (!shouldSuppress) {
        _errorNotifier?.notify(AppFailure.fromNetworkException(mapped));
      }
      throw mapped;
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
