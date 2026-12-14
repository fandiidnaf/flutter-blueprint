import 'package:flutter_blueprint/core/generated/assets.gen.dart';
import 'package:flutter_blueprint/core/widgets/layout/app_dashed_divider.dart';
import 'package:flutter_blueprint/core/widgets/layout/app_header_background.dart';
import 'package:flutter_blueprint/core/widgets/layout/app_sticky_action_bottom_bar.dart';
import 'package:flutter_blueprint/core/widgets/layout/responsive_builder.dart';
import 'package:flutter_blueprint/core/widgets/layout/tab_placeholder_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('Layout widgets', () {
    testWidgets(
      'AppHeaderBackground, AppDashedDivider, and AppStickyActionBottomBar compose cleanly',
      (tester) async {
        var pressed = false;
        await pumpTestApp(
          tester,
          AppHeaderBackground(
            style: AppHeaderStyle.brand,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: const Center(child: AppDashedDivider()),
              bottomNavigationBar: AppStickyActionBottomBar(
                label: 'Confirm',
                onPressed: () => pressed = true,
              ),
            ),
          ),
        );

        await tester.tap(find.text('Confirm'));
        await tester.pump();
        expect(pressed, isTrue);
      },
    );

    testWidgets('ResponsiveBuilder and TabPlaceholderView adapt across widths', (
      tester,
    ) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1.0;

      tester.view.physicalSize = const Size(360, 800);
      await pumpTestApp(
        tester,
        Scaffold(
          body: ResponsiveBuilder(
            compact: (_, _, _) => TabPlaceholderView(
              icon: Assets.icons.icSettings,
              title: 'Settings',
              subtitle: 'Compact subtitle',
            ),
          ),
        ),
      );
      expect(find.text('Settings'), findsOneWidget);

      tester.view.physicalSize = const Size(900, 700);
      await pumpTestApp(
        tester,
        Scaffold(
          body: TabPlaceholderView(
            icon: Assets.icons.icSettings,
            title: 'Settings',
            subtitle: 'Wide subtitle',
          ),
        ),
      );
      expect(find.byType(Row), findsOneWidget);
    });
  });
}
