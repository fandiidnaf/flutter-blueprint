import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_snack_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppSnackBar', () {
    testWidgets('renders floating semantic tones with optional action', (
      tester,
    ) async {
      var actionPressed = false;

      await pumpTestApp(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: <Widget>[
                AppButton.filled(
                  label: 'Info',
                  onPressed: () => AppSnackBar.show(
                    context,
                    message: 'Info notice',
                    tone: AppSnackBarTone.info,
                  ),
                ),
                AppButton.filled(
                  label: 'Success',
                  onPressed: () => AppSnackBar.show(
                    context,
                    message: 'Saved cleanly',
                    tone: AppSnackBarTone.success,
                  ),
                ),
                AppButton.filled(
                  label: 'Warning',
                  onPressed: () => AppSnackBar.show(
                    context,
                    message: 'Check field',
                    tone: AppSnackBarTone.warning,
                    actionLabel: 'Fix',
                    onAction: () => actionPressed = true,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Info'));
      await tester.pumpAndSettle();
      expect(find.text('Info notice'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);

      await tester.tap(find.text('Success'));
      await tester.pumpAndSettle();
      expect(find.text('Info notice'), findsNothing);
      expect(find.text('Saved cleanly'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);

      await tester.tap(find.text('Warning'));
      await tester.pumpAndSettle();
      expect(find.text('Check field'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      await tester.tap(find.text('Fix'));
      await tester.pump();
      expect(actionPressed, isTrue);
    });

    testWidgets('showFailure formats AppFailure code and invokes retry', (
      tester,
    ) async {
      var retried = false;

      await pumpTestApp(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: AppButton.filled(
                label: 'Fail',
                onPressed: () => AppSnackBar.showFailure(
                  context,
                  const AppFailure.network(),
                  onRetry: () => retried = true,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Fail'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.textContaining('Internet connection'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(retried, isTrue);
    });
  });
}
