import 'dart:ui';

import 'package:flutter_blueprint/app.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/di/service_locator.dart';
import 'package:flutter_blueprint/core/generated/assets.gen.dart';
import 'package:flutter_blueprint/core/theme/locale_cubit.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:flutter_blueprint/di/injection.dart';
import 'package:flutter_blueprint/features/example/presentation/pages/example_page.dart';
import 'package:flutter_blueprint/features/home/presentation/pages/home_page.dart';
import 'package:flutter_blueprint/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter_blueprint/navigation/app_router.dart';
import 'package:flutter_blueprint/navigation/shell/app_bottom_navigation_bar.dart';
import 'package:flutter_blueprint/navigation/shell/main_shell_tab.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('MainShellPage, AppBottomNavigationBar & AppNavigationRail', () {
    testWidgets(
      'AppBottomNavigationBar renders SVG icons, switches tab, and passes a11y',
      (tester) async {
        MainShellTab? tappedTab;

        await pumpTestApp(
          tester,
          Scaffold(
            bottomNavigationBar: AppBottomNavigationBar(
              tabs: MainShellTab.values,
              currentBranchIndex: MainShellTab.home.index,
              onSelectTab: (tab) => tappedTab = tab,
            ),
          ),
        );

        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Architecture'), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);

        final svgAssetNames = tester
            .widgetList<SvgPicture>(find.byType(SvgPicture))
            .map((svg) => (svg.bytesLoader as SvgAssetLoader).assetName)
            .toList();

        expect(
          svgAssetNames,
          <String>[
            Assets.icons.icHomePage.path,
            Assets.icons.icFourSquares.path,
            Assets.icons.icSettings.path,
          ],
        );

        await tester.tap(find.text('Settings'));
        await tester.pump();
        expect(tappedTab, MainShellTab.settings);

        await expectAccessibilityGuidelines(tester, checkContrast: true);
      },
    );

    testWidgets(
      'AppBottomNavigationBar exposes tab semantics without duplicate text',
      (tester) async {
        final handle = tester.ensureSemantics();
        try {
          await pumpTestApp(
            tester,
            Scaffold(
              bottomNavigationBar: AppBottomNavigationBar(
                tabs: MainShellTab.values,
                currentBranchIndex: MainShellTab.home.index,
                onSelectTab: (_) {},
              ),
            ),
          );

          final homeSemantics = tester.getSemantics(find.text('Home'));
          expect(homeSemantics.label, contains('Home'));
          expect(homeSemantics.label, contains('Tab 1 of 3'));
          expect(
            homeSemantics.flagsCollection.isSelected,
            Tristate.isTrue,
          );
        } finally {
          handle.dispose();
        }
      },
    );

    testWidgets(
      'MainShellPage switches all 3 tabs in compact layout',
      (tester) async {
        tester.view.physicalSize = const Size(412, 917);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await sl.reset();
        await initDependencies(
          EnvConfig.fromEnvironment(fallbackFlavor: AppFlavor.dev),
        );
        addTearDown(sl.reset);

        await tester.pumpWidget(
          BlueprintApp(
            appRouter: sl<AppRouter>(),
            themeModeCubit: sl<ThemeModeCubit>(),
            localeCubit: sl<LocaleCubit>(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppBottomNavigationBar), findsOneWidget);
        expect(find.byType(HomePage), findsOneWidget);

        await tester.tap(find.text('Architecture').last);
        await tester.pumpAndSettle();
        expect(find.byType(ExamplePage), findsOneWidget);

        await tester.tap(find.text('Settings').last);
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPage), findsOneWidget);
      },
    );

    testWidgets(
      'MainShellPage adapts to collapsed NavigationRail on medium and extended on expanded',
      (tester) async {
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        tester.view.devicePixelRatio = 1.0;

        await sl.reset();
        await initDependencies(
          EnvConfig.fromEnvironment(fallbackFlavor: AppFlavor.dev),
        );
        addTearDown(sl.reset);

        tester.view.physicalSize = const Size(700, 700);
        await tester.pumpWidget(
          BlueprintApp(
            appRouter: sl<AppRouter>(),
            themeModeCubit: sl<ThemeModeCubit>(),
            localeCubit: sl<LocaleCubit>(),
          ),
        );
        await tester.pumpAndSettle();

        final mediumRail = tester.widget<NavigationRail>(
          find.byType(NavigationRail),
        );
        expect(mediumRail.extended, isFalse);
        expect(mediumRail.scrollable, isTrue);

        tester.view.physicalSize = const Size(1024, 768);
        await tester.pumpAndSettle();

        final expandedRail = tester.widget<NavigationRail>(
          find.byType(NavigationRail),
        );
        expect(expandedRail.extended, isTrue);
        expect(expandedRail.scrollable, isTrue);
        await expectAccessibilityGuidelines(
          tester,
          checkTapTarget: false,
          checkContrast: true,
        );
      },
    );

    testWidgets(
      'Back button returns to Home tab first and shows exit confirmation on Home',
      (tester) async {
        tester.view.physicalSize = const Size(412, 917);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await sl.reset();
        await initDependencies(
          EnvConfig.fromEnvironment(fallbackFlavor: AppFlavor.dev),
        );
        addTearDown(sl.reset);

        await tester.pumpWidget(
          BlueprintApp(
            appRouter: sl<AppRouter>(),
            themeModeCubit: sl<ThemeModeCubit>(),
            localeCubit: sl<LocaleCubit>(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Settings').last);
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPage), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(HomePage), findsOneWidget);
        expect(find.text('Exit application?'), findsNothing);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Exit application?'), findsOneWidget);
      },
    );
  });
}
