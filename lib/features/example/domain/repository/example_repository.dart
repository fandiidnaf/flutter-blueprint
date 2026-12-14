import 'package:dart_either/dart_either.dart';
import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/features/example/domain/entity/example_item.dart';

/// Execution scenario for demonstrating success, network, and schema-drift flows.
enum ExampleScenario { success, networkError, schemaError }

/// Domain contract for fetching sample items.
abstract interface class ExampleRepository {
  Future<Either<AppFailure, List<ExampleItem>>> fetchItems({
    ExampleScenario scenario = ExampleScenario.success,
  });
}
