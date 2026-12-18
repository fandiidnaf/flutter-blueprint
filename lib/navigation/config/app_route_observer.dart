import 'package:flutter/widgets.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';

/// Observes `GoRouter` / `Navigator` route transitions and records the active
/// screen into [AppLogger] (`ILogBuffer`) for journey & crash diagnostics.
class AppRouteObserver extends NavigatorObserver {
  AppRouteObserver({required this.logger});

  final AppLogger logger;

  void _trackRoute(
    Route<dynamic>? route, {
    required String action,
    bool updateCurrentRoute = true,
  }) {
    if (route == null) return;
    final name = route.settings.name?.trim();
    if (name != null && name.isNotEmpty) {
      if (updateCurrentRoute) {
        logger.nav(name, action: action);
      } else {
        logger.action('$action -> $name', tag: 'NAV');
      }
      return;
    }

    if (!updateCurrentRoute && route is PopupRoute<dynamic>) {
      logger.action('$action -> ${route.runtimeType}', tag: 'NAV');
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _trackRoute(
      route,
      action: 'Push',
      updateCurrentRoute: route.settings.name?.trim().isNotEmpty ?? false,
    );
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _trackRoute(newRoute, action: 'Replace');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _trackRoute(previousRoute, action: 'Return');
  }
}
