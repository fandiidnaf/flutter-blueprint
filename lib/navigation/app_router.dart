import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/navigation/config/auth_session_notifier.dart';
import 'package:flutter_blueprint/navigation/routes/example_routes.dart';
import 'package:flutter_blueprint/navigation/routes/home_routes.dart';
import 'package:flutter_blueprint/navigation/routes/settings_routes.dart';
import 'package:flutter_blueprint/navigation/shell/main_shell_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Application-wide [GoRouter] configuration composing the 3-tab root
/// [StatefulShellRoute] (`home`, `example`, `settings`) and centralized
/// session redirect hook.
class AppRouter {
  AppRouter({required this.authSessionNotifier, required this.envConfig});

  final AuthSessionNotifier authSessionNotifier;
  final EnvConfig envConfig;

  final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

  late final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: HomeRoutes.home.path,
    refreshListenable: authSessionNotifier,
    redirect: (context, state) {
      // Wire auth route guards here once authentication screens are added.
      return null;
    },
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellPage(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(routes: buildHomeRoutes(envConfig)),
          StatefulShellBranch(routes: exampleRoutes),
          StatefulShellBranch(routes: settingsRoutes),
        ],
      ),
    ],
  );
}
