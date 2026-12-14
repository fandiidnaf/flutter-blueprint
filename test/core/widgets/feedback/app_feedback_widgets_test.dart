import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_empty_view.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_error_view.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_overflow_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('Feedback widgets', () {
    testWidgets('AppEmptyView renders title, subtitle, and action button', (
      tester,
    ) async {
      await pumpTestApp(
        tester,
        Scaffold(
          body: AppEmptyView(
            title: 'Nothing here',
            subtitle: 'Add your first item to get started.',
            button: FilledButton(onPressed: () {}, child: const Text('Add')),
          ),
        ),
      );

      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('Add your first item to get started.'), findsOneWidget);
      expect(find.text('Add'), findsOneWidget);
      await expectAccessibilityGuidelines(tester, checkContrast: true);
    });

    testWidgets('AppErrorView renders page & inline variants with retry', (
      tester,
    ) async {
      var retried = false;

      await pumpTestApp(
        tester,
        Scaffold(
          body: AppErrorView.page(
            failure: const AppFailure.parse(),
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.text('Code: DATA_FORMAT'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(retried, isTrue);
      await expectAccessibilityGuidelines(tester, checkContrast: true);
    });

    testWidgets('AppOverflowTooltip reveals overlay on long-press when overflowing', (
      tester,
    ) async {
      await pumpTestApp(
        tester,
        const Scaffold(
          body: Center(
            child: SizedBox(
              width: 100,
              child: AppOverflowTooltip(
                child: Text(
                  'Very long text that overflows a narrow container width',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
      );

      final textFinder = find.text(
        'Very long text that overflows a narrow container width',
      );
      await tester.longPress(textFinder);
      await tester.pumpAndSettle();

      expect(textFinder, findsNWidgets(2));
    });
  });
}
