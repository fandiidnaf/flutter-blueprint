import 'package:dart_either/dart_either.dart';
import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/error/repository_helper.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/features/example/data/datasource/example_remote_datasource.dart';
import 'package:flutter_blueprint/features/example/domain/entity/example_item.dart';
import 'package:flutter_blueprint/features/example/domain/repository/example_repository.dart';

/// Concrete [ExampleRepository] translating [NetworkException] into [AppFailure].
class ExampleRepositoryImpl implements ExampleRepository {
  const ExampleRepositoryImpl({required this.remoteDataSource, this.logger});

  final ExampleRemoteDataSource remoteDataSource;
  final AppLogger? logger;

  @override
  Future<Either<AppFailure, List<ExampleItem>>> fetchItems({
    ExampleScenario scenario = ExampleScenario.success,
  }) {
    return safeRepositoryCall(() async {
      final models = await remoteDataSource.fetchItems(scenario: scenario);
      return models.map((model) => model.toEntity()).toList(growable: false);
    }, logger: logger);
  }
}
