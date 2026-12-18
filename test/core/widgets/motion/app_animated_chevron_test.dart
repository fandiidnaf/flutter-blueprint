import 'package:flutter_blueprint/core/widgets/motion/app_animated_chevron.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppAnimatedChevron', () {
    testWidgets('rotates turns cleanly between collapsed (0.0) and expanded (0.5)', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AppAnimatedChevron(isExpanded: false)),
        ),
      );
      expect(
        tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
        0.0,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AppAnimatedChevron(isExpanded: true)),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
        0.5,
      );
    });
  });
}
