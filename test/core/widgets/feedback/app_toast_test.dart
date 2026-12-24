import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_toast.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  tearDown(() => AppToast.dismissAll(delayForAnimation: false));

  group('AppToast', () {
    testWidgets('renders tones, replaces previous toast (maxToastLimit 1), and dismisses', (tester) async {
      await pumpTestApp(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: <Widget>[
                AppButton.filled(
                  label: 'Info',
                  onPressed: () => AppToast.show(
                    context,
                    message: 'Info toast',
                    tone: AppToastTone.info,
                  ),
                ),
                AppButton.filled(
                  label: 'Success',
                  onPressed: () => AppToast.show(
                    context,
                    message: 'Saved successfully',
                    tone: AppToastTone.success,
                  ),
                ),
                AppButton.filled(
                  label: 'Persistent',
                  onPressed: () => AppToast.showPersistent(
                    context,
                    message: 'Offline status',
                    tone: AppToastTone.warning,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Info'));
      await tester.pumpAndSettle();
      expect(find.text('Info toast'), findsOneWidget);

      await tester.tap(find.text('Success'));
      await tester.pumpAndSettle();
      expect(find.text('Saved successfully'), findsOneWidget);
      expect(find.text('Info toast'), findsNothing);

      await tester.tap(find.text('Persistent'));
      await tester.pumpAndSettle();
      expect(find.text('Offline status'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Offline status'), findsNothing);

      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('showFailure renders localized message, code, and retry action', (tester) async {
      var retried = false;

      await pumpTestApp(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => AppButton.filled(
              label: 'Fail',
              onPressed: () => AppToast.showFailure(
                context,
                const AppFailure.parse(),
                onRetry: () => retried = true,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Fail'));
      await tester.pumpAndSettle();

      expect(find.textContaining('DATA_FORMAT'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(retried, isTrue);

      await tester.pump(const Duration(seconds: 10));
    });
  });
}
