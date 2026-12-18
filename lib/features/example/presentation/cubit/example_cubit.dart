import 'package:bloc/bloc.dart';
import 'package:flutter_blueprint/core/bloc/safe_emit_mixin.dart';
import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/features/example/domain/repository/example_repository.dart';
import 'package:flutter_blueprint/features/example/presentation/cubit/example_state.dart';

/// Drives the `example` reference slice without a pass-through usecase.
class ExampleCubit extends Cubit<ExampleState> with SafeEmitMixin<ExampleState> {
  ExampleCubit({required this.repository}) : super(const ExampleState());

  final ExampleRepository repository;

  Future<void> loadSample() => _fetch(ExampleScenario.success);

  Future<void> simulateError() => _fetch(ExampleScenario.networkError);

  Future<void> simulateSchemaError() => _fetch(ExampleScenario.schemaError);

  void triggerSnackBarError() {
    emit(state.copyWith(snackBarFailure: const AppFailure.server()));
  }

  void clearSnackBarError() {
    emit(state.copyWith(clearSnackBarFailure: true));
  }

  Future<void> _fetch(ExampleScenario scenario) async {
    emit(
      state.copyWith(
        status: ExampleStatus.loading,
        clearFailure: true,
        clearSnackBarFailure: true,
      ),
    );

    final result = await repository.fetchItems(scenario: scenario);
    if (isClosed) return;
    result.fold(
      ifLeft: (failure) {
        safeEmit(state.copyWith(status: ExampleStatus.failure, failure: failure));
      },
      ifRight: (items) {
        safeEmit(
          state.copyWith(
            status: ExampleStatus.success,
            items: items,
            clearFailure: true,
          ),
        );
      },
    );
  }
}
