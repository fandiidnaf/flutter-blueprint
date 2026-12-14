import 'package:flutter_blueprint/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter_blueprint/navigation/config/app_page_transitions.dart';
import 'package:flutter_blueprint/navigation/config/app_route.dart';
import 'package:flutter_blueprint/navigation/routes/home_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

abstract final class SettingsRoutes {
  static const AppRoute settings = AppRoute(
    name: 'settings',
    path: '/settings',
  );

  static void goSettings(BuildContext context) => context.goRoute(settings);
}

final List<RouteBase> settingsRoutes = <RouteBase>[
  GoRoute(
    name: SettingsRoutes.settings.name,
    path: SettingsRoutes.settings.path,
    pageBuilder: (context, state) => AppPageTransitions.fadeThrough(
      key: state.pageKey,
      name: state.name,
      child: SettingsPage(
        onOpenShowcase: () => HomeRoutes.goHome(context),
      ),
    ),
  ),
];
