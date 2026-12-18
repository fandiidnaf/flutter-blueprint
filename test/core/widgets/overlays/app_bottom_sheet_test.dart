import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppBottomSheet', () {
    testWidgets(
      'renders 16dp + 4dp top accent border, header, subtitle, close button, and footer',
      (tester) async {
        String? result;

        await pumpTestApp(
          tester,
          Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: AppButton.filled(
                  label: 'Open Sheet',
                  ensureMinTapTarget: true,
                  onPressed: () async {
                    result = await showAppBottomSheet<String>(
                      context,
                      routeName: 'TestSheet',
                      builder: (sheetContext) => AppBottomSheet(
                        title: 'Balance Breakdown',
                        subtitle: 'Summary across 2 branches',
                        body: ListView(
                          shrinkWrap: true,
                          children: const <Widget>[
                            ListTile(title: Text('Branch A')),
                            ListTile(title: Text('Branch B')),
                          ],
                        ),
                        footer: AppButton.filled(
                          label: 'Choose Branch',
                          expand: true,
                          ensureMinTapTarget: true,
                          onPressed: () =>
                              Navigator.of(sheetContext).pop('branch_a'),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();

        expect(find.byType(AppBottomSheet), findsOneWidget);
        expect(find.text('Balance Breakdown'), findsOneWidget);
        expect(find.text('Summary across 2 branches'), findsOneWidget);
        expect(find.text('Branch A'), findsOneWidget);

        final decorated = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(AppBottomSheet),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        final decoration = decorated.decoration as BoxDecoration;
        expect(
          decoration.borderRadius,
          const BorderRadius.vertical(top: Radius.circular(AppRadius.large)),
        );
        expect((decoration.border! as Border).top.width, 4);

        await expectAccessibilityGuidelines(tester, checkContrast: true);

        await tester.tap(find.text('Choose Branch'));
        await tester.pumpAndSettle();
        expect(result, 'branch_a');
      },
    );

    testWidgets(
      'removes top MediaQuery safe-area padding from inner ListView body',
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
                  label: 'Open SafeArea Sheet',
                  onPressed: () => showAppBottomSheet<void>(
                    context,
                    builder: (_) => AppBottomSheet(
                      title: 'Options',
                      body: ListView(
                        shrinkWrap: true,
                        children: const <Widget>[Text('First row')],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open SafeArea Sheet'));
        await tester.pumpAndSettle();

        final listContext = tester.element(find.byType(ListView));
        expect(MediaQuery.paddingOf(listContext).top, 0);
        expect(MediaQuery.paddingOf(listContext).bottom, 0);
      },
    );
  });
}
