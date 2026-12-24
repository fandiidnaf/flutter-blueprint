import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/core/error/repository_helper.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/l10n/gen/app_localizations_en.dart';
import 'package:flutter_blueprint/l10n/gen/app_localizations_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppFailure & safeRepositoryCall', () {
    test('maps NetworkException variants to expected AppFailure types', () {
      expect(
        AppFailure.fromNetworkException(
          const NetworkException(type: NetworkExceptionType.noConnection),
        ).type,
        AppFailureType.network,
      );
      expect(
        AppFailure.fromNetworkException(
          const NetworkException(type: NetworkExceptionType.receiveTimeout),
        ).type,
        AppFailureType.receiveTimeout,
      );
      expect(
        AppFailure.fromNetworkException(
          const NetworkException(type: NetworkExceptionType.unauthorized),
        ).type,
        AppFailureType.unauthorized,
      );
      expect(
        AppFailure.fromNetworkException(
          const NetworkException(
            type: NetworkExceptionType.parse,
            debugDetail: 'bad field',
          ),
        ),
        const AppFailure.parse(debugDetail: 'bad field'),
      );
    });

    test('resolves localized messages cleanly in en and id', () {
      final en = AppLocalizationsEn();
      final id = AppLocalizationsId();

      expect(
        const AppFailure.network().toLocalizedMessage(en),
        contains('network'),
      );
      expect(
        const AppFailure.parse().toLocalizedMessage(id),
        contains('Data dari server'),
      );
      expect(const AppFailure.parse().displayCode, AppFailure.dataFormatCode);
    });

    test('safeRepositoryCall returns Right on success and Left on errors', () async {
      final ok = await safeRepositoryCall(() async => 42);
      expect(ok.isRight, isTrue);

      final parseErr = await safeRepositoryCall<int>(
        () async => throw const FormatException('bad json'),
        logger: const AppLogger(enabled: false),
      );
      expect(
        parseErr.fold(ifLeft: (f) => f.type, ifRight: (_) => null),
        AppFailureType.parse,
      );

      final unexpected = await safeRepositoryCall<int>(
        () async => throw StateError('boom'),
      );
      expect(
        unexpected.fold(ifLeft: (f) => f.type, ifRight: (_) => null),
        AppFailureType.unexpected,
      );
    });
  });
}
