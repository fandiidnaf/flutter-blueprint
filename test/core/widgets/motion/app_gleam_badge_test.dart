import 'package:flutter_blueprint/core/widgets/motion/app_gleam_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppGleamBadge', () {
    testWidgets('renders label, pulses via triggerGleam, and meets a11y', (
      tester,
    ) async {
      final badgeKey = GlobalKey<AppGleamBadgeState>();
      await pumpTestApp(
        tester,
        Scaffold(
          body: Center(
            child: AppGleamBadge(
              key: badgeKey,
              label: 'Free Admin Fee',
              autoAnimate: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Free Admin Fee'), findsOneWidget);
      await expectAccessibilityGuidelines(tester, checkTapTarget: false);

      badgeKey.currentState!.triggerGleam();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Free Admin Fee'), findsOneWidget);
    });

    testWidgets('renders static pill when reduced motion is enabled', (
      tester,
    ) async {
      await pumpTestApp(
        tester,
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Center(child: AppGleamBadge(label: 'Free Admin Fee')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Free Admin Fee'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppGleamBadge),
          matching: find.byType(Transform),
        ),
        findsNothing,
      );
    });
  });
}
