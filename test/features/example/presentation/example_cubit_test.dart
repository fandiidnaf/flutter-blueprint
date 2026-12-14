import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/features/example/data/datasource/example_remote_datasource.dart';
import 'package:flutter_blueprint/features/example/data/repository/example_repository_impl.dart';
import 'package:flutter_blueprint/features/example/presentation/cubit/example_cubit.dart';
import 'package:flutter_blueprint/features/example/presentation/cubit/example_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExampleCubit', () {
    ExampleCubit buildCubit() => ExampleCubit(
      repository: const ExampleRepositoryImpl(
        remoteDataSource: ExampleRemoteDataSourceImpl(),
      ),
    );

    blocTest<ExampleCubit, ExampleState>(
      'emits loading then success on loadSample',
      build: buildCubit,
      act: (cubit) => cubit.loadSample(),
      expect: () => <Matcher>[
        isA<ExampleState>().having(
          (s) => s.status,
          'status',
          ExampleStatus.loading,
        ),
        isA<ExampleState>()
            .having((s) => s.status, 'status', ExampleStatus.success)
            .having((s) => s.items, 'items', hasLength(3)),
      ],
    );

    blocTest<ExampleCubit, ExampleState>(
      'emits loading then failure on simulateSchemaError',
      build: buildCubit,
      act: (cubit) => cubit.simulateSchemaError(),
      expect: () => <Matcher>[
        isA<ExampleState>().having(
          (s) => s.status,
          'status',
          ExampleStatus.loading,
        ),
        isA<ExampleState>()
            .having((s) => s.status, 'status', ExampleStatus.failure)
            .having((s) => s.failure?.type, 'failure.type', AppFailureType.parse),
      ],
    );
  });
}
