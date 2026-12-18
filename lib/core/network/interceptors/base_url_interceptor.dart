import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/config/api_host.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/network/request_extra_keys.dart';

/// Resolves `options.baseUrl` dynamically from [ApiHost] and [EnvConfig].
class BaseUrlInterceptor extends Interceptor {
  BaseUrlInterceptor({required this.envConfig});

  final EnvConfig envConfig;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final hostExtra = options.extra[apiHostExtraKey];
    final host = hostExtra is ApiHost ? hostExtra : ApiHost.main;
    options.baseUrl = envConfig.baseUrlFor(host);
    handler.next(options);
  }
}
