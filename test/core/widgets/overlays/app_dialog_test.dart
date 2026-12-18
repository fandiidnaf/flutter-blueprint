import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/overlays/app_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppDialog', () {
    testWidgets(
      'showAppConfirmDialog resolves true on confirm and false on cancel',
      (tester) async {
        bool? confirmed;

        await pumpTestApp(
          tester,
          Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: AppButton.filled(
                  label: 'Confirm Trigger',
                  onPressed: () async {
                    confirmed = await showAppConfirmDialog(
                      context,
                      routeName: 'ConfirmTestDialog',
                      title: 'Delete item?',
                      message: 'This action cannot be undone.',
                      cancelLabel: 'Cancel',
                      confirmLabel: 'Delete',
                      tone: AppDialogTone.danger,
                      icon: Icons.delete_outline,
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Confirm Trigger'));
        await tester.pumpAndSettle();

        expect(find.byType(AppDialog), findsOneWidget);
        expect(find.text('Delete item?'), findsOneWidget);
        await expectAccessibilityGuidelines(tester, checkContrast: true);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(confirmed, isFalse);

        await tester.tap(find.text('Confirm Trigger'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(confirmed, isTrue);
      },
    );

    testWidgets('showAppInfoDialog renders single action and closes cleanly', (
      tester,
    ) async {
      await pumpTestApp(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: AppButton.filled(
                label: 'Info Trigger',
                onPressed: () => showAppInfoDialog(
                  context,
                  title: 'Notice',
                  message: 'Sync completed.',
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Info Trigger'));
      await tester.pumpAndSettle();

      expect(find.text('Notice'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      await expectAccessibilityGuidelines(tester, checkContrast: true);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(AppDialog), findsNothing);
    });

    testWidgets(
      'removes top MediaQuery safe-area padding from dialog ListView body',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        tester.view.padding = const FakeViewPadding(top: 59, bottom: 34);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);

        await pumpTestApp(
          tester,
          Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: AppButton.filled(
                  label: 'SafeArea Dialog',
                  onPressed: () => showAppInfoDialog(
                    context,
                    title: 'Safe Notice',
                    message: 'Should start flush without extra top padding.',
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('SafeArea Dialog'));
        await tester.pumpAndSettle();

        final listContext = tester.element(find.byType(ListView));
        expect(MediaQuery.paddingOf(listContext).top, 0);
        expect(MediaQuery.paddingOf(listContext).bottom, 0);
      },
    );
  });
}
