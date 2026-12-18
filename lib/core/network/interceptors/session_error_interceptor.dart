import 'package:dio/dio.dart';

/// Detects authentication expiry (`401`) and notifies session listeners.
class SessionErrorInterceptor extends Interceptor {
  SessionErrorInterceptor({required this.onUnauthorized});

  final void Function() onUnauthorized;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      onUnauthorized();
    }
    handler.next(err);
  }
}
