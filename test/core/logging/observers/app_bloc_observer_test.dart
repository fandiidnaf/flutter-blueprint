import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/logging/buffer/app_log_buffer.dart';
import 'package:flutter_blueprint/core/logging/models/log_fields_convertible.dart';
import 'package:flutter_blueprint/core/logging/models/log_level.dart';
import 'package:flutter_blueprint/core/logging/observers/app_bloc_observer.dart';
import 'package:flutter_test/flutter_test.dart';

class _SampleEvent implements LogFieldsConvertible {
  const _SampleEvent({required this.email, required this.password});

  final String email;
  final String password;

  @override
  Map<String, Object?> toLogFields() => <String, Object?>{
    'email': email,
    'password': password,
  };
}

class _SampleState extends Equatable implements LogFieldsConvertible {
  const _SampleState({
    required this.isLoading,
    this.items = const <String>[],
    this.failure,
  });

  final bool isLoading;
  final List<String> items;
  final AppFailure? failure;

  @override
  Map<String, Object?> toLogFields() => <String, Object?>{
    'isLoading': isLoading,
    'items': items,
    'failure': failure,
  };

  @override
  List<Object?> get props => <Object?>[isLoading, items, failure];
}

class _SampleBloc extends Bloc<_SampleEvent, int> {
  _SampleBloc() : super(0) {
    on<_SampleEvent>((_, emit) => emit(state + 1));
  }
}

void main() {
  test('AppBlocObserver logs bloc events, state changes, and errors into buffer', () async {
    final buffer = InMemoryLogBuffer();
    final logger = AppLogger(enabled: false, buffer: buffer);
    logger.setCurrentRoute('/example');

    final observer = AppBlocObserver(logger: logger);
    final bloc = _SampleBloc();

    observer.onEvent(
      bloc,
      const _SampleEvent(email: 'user@example.com', password: 'SecretPassword123'),
    );
    observer.onChange(bloc, const Change<int>(currentState: 0, nextState: 1));
    observer.onError(bloc, StateError('boom'), StackTrace.current);

    expect(buffer.logs, hasLength(3));
    expect(buffer.logs[0].category, AppLogCategory.bloc);
    expect(buffer.logs[0].message, contains('email: user@example.com'));
    expect(buffer.logs[0].message, contains('password: Sec***123'));
    expect(buffer.logs[0].route, '/example');
    expect(buffer.logs[1].message, contains('0 -> 1'));
    expect(buffer.logs[2].level, AppLogLevel.error);
    expect(buffer.logs[2].isErrorEvent, isTrue);

    await bloc.close();
  });

  test('AppBlocObserver.formatTransitionDiff renders multi-line named-field diffs and collapses lists', () {
    final previous = _SampleState(
      isLoading: true,
      items: List<String>.generate(50, (i) => 'Item $i'),
      failure: const AppFailure.validation(
        message: 'Invalid input payload',
        code: 'INVALID',
        statusCode: 400,
      ),
    );
    const next = _SampleState(isLoading: false);

    final diff = AppBlocObserver.formatTransitionDiff(previous, next);
    expect(diff, contains('  isLoading: true -> false'));
    expect(diff, contains('  items: [...x(50)] -> []'));
    expect(
      diff,
      contains(
        '  failure: AppFailure(type: validation, message: Invalid input payload, code: INVALID, statusCode: 400) -> null',
      ),
    );
  });
}
