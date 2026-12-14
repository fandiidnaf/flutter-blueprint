import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/features/home/presentation/pages/home_page.dart';
import 'package:flutter_blueprint/navigation/config/app_page_transitions.dart';
import 'package:flutter_blueprint/navigation/config/app_route.dart';
import 'package:flutter_blueprint/navigation/routes/example_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

abstract final class HomeRoutes {
  static const AppRoute home = AppRoute(name: 'home', path: '/home');

  static void goHome(BuildContext context) => context.goRoute(home);
}

List<RouteBase> buildHomeRoutes(EnvConfig envConfig) => <RouteBase>[
  GoRoute(
    name: HomeRoutes.home.name,
    path: HomeRoutes.home.path,
    pageBuilder: (context, state) => AppPageTransitions.fadeThrough(
      key: state.pageKey,
      name: state.name,
      child: HomePage(
        envConfig: envConfig,
        onOpenExample: () => ExampleRoutes.goExample(context),
      ),
    ),
  ),
];
