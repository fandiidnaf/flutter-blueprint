import 'package:flutter_blueprint/core/widgets/buttons/app_adaptive_button_row.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppAdaptiveButtonRow', () {
    testWidgets(
      'lays out buttons side by side with equal width and height when labels fit',
      (tester) async {
        await pumpTestApp(
          tester,
          Scaffold(
            body: Center(
              child: SizedBox(
                width: 440,
                child: AppAdaptiveButtonRow(
                  buttons: <AppButton>[
                    AppButton.outlined(
                      label: 'Share',
                      leadingIcon: const Icon(Icons.share),
                      expand: true,
                      onPressed: () {},
                    ),
                    AppButton.filled(
                      label: 'Support',
                      leadingIcon: const Icon(Icons.support_agent),
                      expand: true,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final shareRect = tester.getRect(
          find.widgetWithText(AppButton, 'Share'),
        );
        final supportRect = tester.getRect(
          find.widgetWithText(AppButton, 'Support'),
        );

        expect(shareRect.top, closeTo(supportRect.top, 0.5));
        expect(shareRect.height, closeTo(supportRect.height, 0.5));
        expect(shareRect.width, closeTo(supportRect.width, 0.5));
        expect(supportRect.left, greaterThan(shareRect.right));
      },
    );

    testWidgets(
      'auto-stacks vertically when labels exceed equal horizontal slot width',
      (tester) async {
        await pumpTestApp(
          tester,
          Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: AppAdaptiveButtonRow(
                  buttons: <AppButton>[
                    AppButton.outlined(
                      label: 'Cancel',
                      leadingIcon: const Icon(Icons.close),
                      expand: true,
                      onPressed: () {},
                    ),
                    AppButton.filled(
                      label: 'Contact Support Team',
                      leadingIcon: const Icon(Icons.support_agent),
                      expand: true,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final cancelRect = tester.getRect(
          find.widgetWithText(AppButton, 'Cancel'),
        );
        final supportRect = tester.getRect(
          find.widgetWithText(AppButton, 'Contact Support Team'),
        );

        expect(supportRect.top, greaterThan(cancelRect.bottom));
        expect(cancelRect.width, closeTo(300, 0.5));
        expect(supportRect.width, closeTo(300, 0.5));
      },
    );
  });
}
