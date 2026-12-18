import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/overlays/app_selection_bottom_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('showAppSelectionBottomSheet', () {
    testWidgets(
      'filters options when searchable, marks selected item, and returns choice',
      (tester) async {
        String? selected;

        await pumpTestApp(
          tester,
          Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: AppButton.filled(
                  label: 'Pick',
                  onPressed: () async {
                    selected = await showAppSelectionBottomSheet<String>(
                      context,
                      title: 'Choose Branch',
                      searchable: true,
                      selectedValue: 'a',
                      options: const <AppSelectionOption<String>>[
                        AppSelectionOption<String>(
                          value: 'a',
                          label: 'Downtown Hub',
                          subtitle: 'Zone 1',
                          trailingText: 'Active',
                        ),
                        AppSelectionOption<String>(
                          value: 'b',
                          label: 'Riverside Annex',
                          subtitle: 'Zone 2',
                          trailingText: 'Standby',
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Pick'));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.check), findsOneWidget);
        await expectAccessibilityGuidelines(tester, checkContrast: true);

        await tester.enterText(find.byType(TextFormField), 'Riverside');
        await tester.pumpAndSettle();

        expect(find.text('Downtown Hub'), findsNothing);
        expect(find.text('Riverside Annex'), findsOneWidget);

        await tester.tap(find.text('Riverside Annex'));
        await tester.pumpAndSettle();

        expect(selected, 'b');
      },
    );
  });
}
