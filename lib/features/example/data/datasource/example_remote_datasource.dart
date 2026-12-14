import 'package:flutter_blueprint/core/error/network_exception.dart';
import 'package:flutter_blueprint/features/example/data/model/example_item_model.dart';
import 'package:flutter_blueprint/features/example/domain/repository/example_repository.dart';

/// Demo datasource simulating valid JSON, connection failures, and schema drift.
abstract interface class ExampleRemoteDataSource {
  Future<List<ExampleItemModel>> fetchItems({
    ExampleScenario scenario = ExampleScenario.success,
  });
}

class ExampleRemoteDataSourceImpl implements ExampleRemoteDataSource {
  const ExampleRemoteDataSourceImpl();

  static const List<Map<String, dynamic>> _samplePayload =
      <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'item-1',
          'name': 'Starter Workspace Kit',
          'price': 35000,
          'subtitle': 'Clean Architecture',
        },
        <String, dynamic>{
          'id': 'item-2',
          'name': 'Design Token Pack',
          'price': 60000,
          'subtitle': null,
        },
        <String, dynamic>{
          'id': 'item-3',
          'name': 'Linter Guardrail Suite',
          'price': 50000,
          'subtitle': 'Static Analysis',
        },
      ];

  static const List<Map<String, dynamic>> _schemaDriftPayload =
      <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'item-1',
          'name': 'Starter Workspace Kit',
          'price': 'invalid-type',
        },
      ];

  @override
  Future<List<ExampleItemModel>> fetchItems({
    ExampleScenario scenario = ExampleScenario.success,
  }) async {
    switch (scenario) {
      case ExampleScenario.success:
        return _samplePayload
            .map(ExampleItemModel.fromJson)
            .toList(growable: false);
      case ExampleScenario.networkError:
        throw const NetworkException(type: NetworkExceptionType.noConnection);
      case ExampleScenario.schemaError:
        return _schemaDriftPayload
            .map(ExampleItemModel.fromJson)
            .toList(growable: false);
    }
  }
}
