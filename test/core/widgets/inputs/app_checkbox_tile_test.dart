import 'package:flutter_blueprint/core/widgets/inputs/app_checkbox_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('AppCheckboxTile toggles value and meets accessibility rules', (
    tester,
  ) async {
    var current = false;

    await pumpTestApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: AppCheckboxTile(
              value: current,
              label: 'Save to quick access',
              subtitle: 'Appears in your saved items list',
              onChanged: (next) => setState(() => current = next),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Save to quick access'), findsOneWidget);
    expect(find.text('Appears in your saved items list'), findsOneWidget);
    await expectAccessibilityGuidelines(tester);

    await tester.tap(find.byType(AppCheckboxTile));
    await tester.pumpAndSettle();
    expect(current, isTrue);
  });
}
