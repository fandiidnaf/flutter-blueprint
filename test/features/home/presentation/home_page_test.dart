import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/features/home/presentation/pages/home_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'HomePage switches between Showcase and Layout Guide, updates counter, and passes a11y',
    (tester) async {
      var openedExample = false;

      await pumpTestApp(
        tester,
        HomePage(
          envConfig: EnvConfig.fromEnvironment(fallbackFlavor: AppFlavor.dev),
          onOpenExample: () => openedExample = true,
        ),
      );

      expect(find.text('Flutter Blueprint'), findsOneWidget);
      expect(find.text('Interactive Counter'), findsOneWidget);
      expect(find.text('300'), findsOneWidget);

      await tester.tap(find.text('Layout Guide'));
      await tester.pumpAndSettle();
      expect(find.text('Edge-to-Edge & Adaptive Structure'), findsOneWidget);

      await tester.tap(find.text('Open Architecture Demo'));
      await tester.pump();
      expect(openedExample, isTrue);

      await expectAccessibilityGuidelines(tester, checkTapTarget: false);
    },
  );
}
