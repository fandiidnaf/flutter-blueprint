import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/features/example/data/datasource/example_remote_datasource.dart';
import 'package:flutter_blueprint/features/example/data/repository/example_repository_impl.dart';
import 'package:flutter_blueprint/features/example/domain/repository/example_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExampleRepositoryImpl', () {
    const repository = ExampleRepositoryImpl(
      remoteDataSource: ExampleRemoteDataSourceImpl(),
    );

    test('returns entities on success scenario', () async {
      final result = await repository.fetchItems();
      expect(result.isRight, isTrue);
      final items = result.fold(
        ifLeft: (_) => const <Object>[],
        ifRight: (value) => value,
      );
      expect(items, hasLength(3));
    });

    test('maps networkError and schemaError into typed AppFailure', () async {
      final networkResult = await repository.fetchItems(
        scenario: ExampleScenario.networkError,
      );
      expect(
        networkResult.fold(ifLeft: (f) => f.type, ifRight: (_) => null),
        AppFailureType.network,
      );

      final schemaResult = await repository.fetchItems(
        scenario: ExampleScenario.schemaError,
      );
      expect(
        schemaResult.fold(ifLeft: (f) => f.type, ifRight: (_) => null),
        AppFailureType.parse,
      );
    });
  });
}
