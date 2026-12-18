import 'package:bloc/bloc.dart';
import 'package:flutter_blueprint/core/bloc/safe_emit_mixin.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestCounterCubit extends Cubit<int> with SafeEmitMixin<int> {
  _TestCounterCubit() : super(0);

  void emitSafely(int value) => safeEmit(value);
}

void main() {
  group('SafeEmitMixin', () {
    test('emits states while cubit is open', () {
      final cubit = _TestCounterCubit();
      addTearDown(cubit.close);

      cubit.emitSafely(1);
      cubit.emitSafely(2);

      expect(cubit.state, 2);
    });

    test('no-ops without throwing StateError after cubit is closed', () async {
      final cubit = _TestCounterCubit();
      await cubit.close();

      expect(() => cubit.emitSafely(99), returnsNormally);
      expect(cubit.state, 0);
    });
  });
}
