import 'package:flutter_blueprint/core/widgets/inputs/app_text_form_field.dart';
import 'package:flutter_blueprint/core/widgets/inputs/quantity_stepper.dart';
import 'package:flutter_blueprint/core/widgets/inputs/segmented_tab_switch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('Input widgets', () {
    testWidgets('AppTextFormField supports clear button and obscure toggle', (
      tester,
    ) async {
      final searchCtrl = TextEditingController(text: 'abc');
      addTearDown(searchCtrl.dispose);

      await pumpTestApp(
        tester,
        Scaffold(
          body: Column(
            children: <Widget>[
              AppTextFormField.search(
                hintText: 'Search',
                controller: searchCtrl,
              ),
              const AppTextFormField(
                hintText: 'Password',
                labelText: 'Password',
                isObscure: true,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(searchCtrl.text, isEmpty);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('QuantityStepper increments, decrements, and enforces maxQuantity', (
      tester,
    ) async {
      var qty = 1;
      await pumpTestApp(
        tester,
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return QuantityStepper(
                quantity: qty,
                maxQuantity: 3,
                decrementTooltip: 'Decrease',
                incrementTooltip: 'Increase',
                onDecrement: () => setState(() => qty--),
                onIncrement: () => setState(() => qty++),
                onQuantityChanged: (value) => setState(() => qty = value),
              );
            },
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(qty, 2);

      await tester.enterText(find.byType(TextFormField), '99');
      await tester.pump();
      expect(qty, 2);

      await tester.tap(find.byIcon(Icons.remove));
      await tester.pump();
      expect(qty, 1);
    });

    testWidgets('SegmentedTabSwitch switches options and passes semantics', (
      tester,
    ) async {
      var selected = 'a';
      await pumpTestApp(
        tester,
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return SegmentedTabSwitch<String>(
                options: const <SegmentedTabOption<String>>[
                  SegmentedTabOption<String>(value: 'a', label: 'First'),
                  SegmentedTabOption<String>(value: 'b', label: 'Second'),
                ],
                selectedValue: selected,
                onChanged: (next) => setState(() => selected = next),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Second'));
      await tester.pumpAndSettle();
      expect(selected, 'b');

      await expectAccessibilityGuidelines(
        tester,
        checkTapTarget: false,
        checkContrast: true,
      );
    });
  });
}
