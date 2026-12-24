import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/overlays/app_exit_confirmation_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('showAppExitConfirmationDialog confirms and cancels cleanly', (tester) async {
    var exited = false;
    bool? result;

    await pumpTestApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: AppButton.filled(
              label: 'ExitTrigger',
              onPressed: () async {
                result = await showAppExitConfirmationDialog(
                  context,
                  onConfirmExit: () => exited = true,
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('ExitTrigger'));
    await tester.pumpAndSettle();

    expect(find.text('Exit application?'), findsOneWidget);
    await expectAccessibilityGuidelines(tester, checkContrast: true);

    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
    expect(exited, isFalse);

    await tester.tap(find.text('ExitTrigger'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exit'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(exited, isTrue);
  });
}
