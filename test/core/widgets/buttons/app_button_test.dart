import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppButton', () {
    testWidgets('renders variants, blocks tap while loading, and passes a11y', (
      tester,
    ) async {
      var tapCount = 0;

      await pumpTestApp(
        tester,
        Scaffold(
          body: Column(
            children: <Widget>[
              AppButton.filled(
                label: 'Continue',
                ensureMinTapTarget: true,
                onPressed: () => tapCount++,
              ),
              AppButton.outlined(
                label: 'Cancel',
                ensureMinTapTarget: true,
                onPressed: () {},
              ),
              AppButton.tonal(
                label: 'Reset',
                ensureMinTapTarget: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(tapCount, 1);

      await expectAccessibilityGuidelines(tester, checkContrast: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton.tonal(
              label: 'Loading',
              isLoading: true,
              ensureMinTapTarget: true,
              onPressed: () => tapCount++,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(CircularProgressIndicator));
      await tester.pump();
      expect(tapCount, 1);
    });
  });
}
