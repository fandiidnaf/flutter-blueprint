import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable route descriptor pairing a unique GoRouter [name] and [path].
@immutable
class AppRoute {
  const AppRoute({required this.name, required this.path});

  /// Unique GoRouter route name used by named navigation (`goNamed` / `pushNamed`).
  final String name;

  /// Full path (for top-level routes) or relative segment (for nested routes).
  final String path;
}

/// Type-safe [AppRoute] navigation helpers on [BuildContext].
extension NavigationContextExt on BuildContext {
  void goRoute(
    AppRoute route, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? extra,
  }) {
    goNamed(
      route.name,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
      extra: extra,
    );
  }

  Future<T?> pushRoute<T extends Object?>(
    AppRoute route, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? extra,
  }) {
    return pushNamed<T>(
      route.name,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
      extra: extra,
    );
  }

  void pushReplacementRoute(
    AppRoute route, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? extra,
  }) {
    pushReplacementNamed(
      route.name,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
      extra: extra,
    );
  }

  void replaceRoute(
    AppRoute route, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? extra,
  }) {
    replaceNamed(
      route.name,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
      extra: extra,
    );
  }

  void popRoute<T extends Object?>([T? result]) {
    if (canPop()) {
      pop<T>(result);
    }
  }
}
