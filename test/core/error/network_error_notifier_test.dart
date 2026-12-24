import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/error/network_error_notifier.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NetworkErrorNotifier', () {
    test('deduplicates identical failures within dedupeWindow', () async {
      var now = DateTime(2026, 12, 24, 10);
      final notifier = NetworkErrorNotifier(
        dedupeWindow: const Duration(seconds: 3),
        clock: () => now,
      );
      final received = <AppFailure>[];
      final sub = notifier.stream.listen(received.add);

      notifier.notify(const AppFailure.connectionTimeout());
      now = now.add(const Duration(seconds: 1));
      notifier.notify(const AppFailure.connectionTimeout());
      now = now.add(const Duration(seconds: 3));
      notifier.notify(const AppFailure.connectionTimeout());

      await Future<void>.delayed(Duration.zero);
      expect(received, hasLength(2));

      await sub.cancel();
      notifier.dispose();
    });

    test('emits distinct failure types immediately', () async {
      final notifier = NetworkErrorNotifier();
      final received = <AppFailure>[];
      final sub = notifier.stream.listen(received.add);

      notifier.notify(const AppFailure.network());
      notifier.notify(const AppFailure.server(statusCode: 503));

      await Future<void>.delayed(Duration.zero);
      expect(received, hasLength(2));

      await sub.cancel();
      notifier.dispose();
    });
  });

  group('AppFailure timeout & connectivity helpers', () {
    test('maps granular NetworkExceptionType values and classifies phases', () {
      final connTimeout = AppFailure.fromNetworkException(
        const NetworkException(type: NetworkExceptionType.connectionTimeout),
      );
      final recvTimeout = AppFailure.fromNetworkException(
        const NetworkException(type: NetworkExceptionType.receiveTimeout),
      );
      final badCert = AppFailure.fromNetworkException(
        const NetworkException(type: NetworkExceptionType.badCertificate),
      );
      final cancelled = AppFailure.fromNetworkException(
        const NetworkException(type: NetworkExceptionType.cancelled),
      );

      expect(connTimeout.isClientNetworkIssue, isTrue);
      expect(connTimeout.isTimeout, isTrue);
      expect(recvTimeout.isClientNetworkIssue, isFalse);
      expect(recvTimeout.isTimeout, isTrue);
      expect(badCert.type, AppFailureType.badCertificate);
      expect(cancelled.type, AppFailureType.cancelled);
    });
  });
}
