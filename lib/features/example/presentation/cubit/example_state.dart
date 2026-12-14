import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/features/example/domain/entity/example_item.dart';

enum ExampleStatus { initial, loading, success, failure }

/// Immutable presentation state for `ExamplePage`.
class ExampleState extends Equatable {
  const ExampleState({
    this.status = ExampleStatus.initial,
    this.items = const <ExampleItem>[],
    this.failure,
    this.snackBarFailure,
  });

  final ExampleStatus status;
  final List<ExampleItem> items;
  final AppFailure? failure;
  final AppFailure? snackBarFailure;

  ExampleState copyWith({
    ExampleStatus? status,
    List<ExampleItem>? items,
    AppFailure? failure,
    AppFailure? snackBarFailure,
    bool clearFailure = false,
    bool clearSnackBarFailure = false,
  }) {
    return ExampleState(
      status: status ?? this.status,
      items: items ?? this.items,
      failure: clearFailure ? null : (failure ?? this.failure),
      snackBarFailure: clearSnackBarFailure
          ? null
          : (snackBarFailure ?? this.snackBarFailure),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, items, failure, snackBarFailure];
}
