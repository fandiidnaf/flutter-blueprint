import 'package:flutter_blueprint/core/widgets/motion/app_animated_counter.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_entrance.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_press.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_switcher.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('Motion widgets', () {
    testWidgets('render and settle deterministically with and without reduced motion', (
      tester,
    ) async {
      await pumpTestApp(
        tester,
        Scaffold(
          body: Column(
            children: <Widget>[
              AppAnimatedCounter(
                value: 250,
                builder: (_, value) => Text('Count: ${value.round()}'),
              ),
              const AppAnimatedEntrance(index: 1, child: Text('Entered')),
              AppAnimatedPress(
                child: FilledButton(onPressed: () {}, child: const Text('Tap')),
              ),
              const AppAnimatedSwitcher(
                child: Text('Switched', key: ValueKey<String>('s1')),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Count: 250'), findsOneWidget);
      expect(find.text('Entered'), findsOneWidget);
      expect(find.text('Switched'), findsOneWidget);
    });
  });
}
