import 'package:flutter_blueprint/app.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/di/service_locator.dart';
import 'package:flutter_blueprint/core/theme/locale_cubit.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:flutter_blueprint/di/injection.dart';
import 'package:flutter_blueprint/navigation/app_router.dart';
import 'package:flutter_blueprint/navigation/routes/example_routes.dart';
import 'package:flutter_blueprint/navigation/routes/home_routes.dart';
import 'package:flutter_blueprint/navigation/routes/settings_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

List<GoRoute> _collectGoRoutes(List<RouteBase> routes) {
  final collected = <GoRoute>[];
  for (final route in routes) {
    if (route is GoRoute) {
      collected.add(route);
      collected.addAll(_collectGoRoutes(route.routes));
    } else if (route is ShellRoute) {
      collected.addAll(_collectGoRoutes(route.routes));
    } else if (route is StatefulShellRoute) {
      for (final branch in route.branches) {
        collected.addAll(_collectGoRoutes(branch.routes));
      }
    }
  }
  return collected;
}

void main() {
  group('AppRouter & modular AppRoute contracts', () {
    setUp(() async {
      await sl.reset();
      await initDependencies(
        EnvConfig.fromEnvironment(fallbackFlavor: AppFlavor.dev),
      );
    });

    tearDown(() async {
      await sl.reset();
    });

    test('all registered GoRoutes have non-empty unique names and paths', () {
      final router = sl<AppRouter>().router;
      final goRoutes = _collectGoRoutes(router.configuration.routes);

      expect(goRoutes, isNotEmpty);

      final names = <String>[];
      for (final route in goRoutes) {
        expect(route.name, isNotNull);
        expect(route.name!.trim(), isNotEmpty);
        expect(route.path.trim(), isNotEmpty);
        names.add(route.name!);
      }

      expect(names.toSet().length, names.length);
      expect(
        names,
        containsAll(<String>[
          HomeRoutes.home.name,
          ExampleRoutes.example.name,
          SettingsRoutes.settings.name,
        ]),
      );
    });

    testWidgets('feature route helpers navigate cleanly across tabs', (
      tester,
    ) async {
      await tester.pumpWidget(
        BlueprintApp(
          appRouter: sl<AppRouter>(),
          themeModeCubit: sl<ThemeModeCubit>(),
          localeCubit: sl<LocaleCubit>(),
        ),
      );
      await tester.pumpAndSettle();

      final homeContext = tester.element(find.byType(Card).first);
      ExampleRoutes.goExample(homeContext);
      await tester.pumpAndSettle();
      expect(find.text('Architecture Demo'), findsOneWidget);

      final exampleContext = tester.element(find.text('Architecture Demo'));
      SettingsRoutes.goSettings(exampleContext);
      await tester.pumpAndSettle();
      expect(find.text('Appearance & Locale'), findsNWidgets(2));

      final settingsContext = tester.element(
        find.text('Appearance & Locale').first,
      );
      HomeRoutes.goHome(settingsContext);
      await tester.pumpAndSettle();
      expect(find.text('Interactive Counter'), findsOneWidget);
    });
  });
}
