import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Shared `GoRouter` page transition builders aligned with [AppMotion].
///
/// Automatically falls back to instant transitions when
/// `MediaQuery.disableAnimationsOf(context)` is `true`.
abstract final class AppPageTransitions {
  /// Platform-adaptive transition for pushed detail/flow routes.
  ///
  /// Uses [MaterialPage] so `AppTheme`'s `PageTransitionsTheme` provides
  /// interactive iOS/macOS Cupertino edge-swipe back + parallax and Android
  /// predictive back, while honoring `PopScope` and OS reduced motion.
  static MaterialPage<T> adaptive<T>({
    required LocalKey key,
    required Widget child,
    String? name,
    Object? arguments,
    String? restorationId,
    bool maintainState = true,
    bool fullscreenDialog = false,
  }) {
    return MaterialPage<T>(
      key: key,
      name: name,
      arguments: arguments,
      restorationId: restorationId,
      maintainState: maintainState,
      fullscreenDialog: fullscreenDialog,
      child: child,
    );
  }

  /// Subtle horizontal slide + fade transition for pushed detail/flow routes.
  static CustomTransitionPage<T> slideFade<T>({
    required LocalKey key,
    required Widget child,
    String? name,
    Object? arguments,
    String? restorationId,
  }) {
    return CustomTransitionPage<T>(
      key: key,
      name: name,
      arguments: arguments,
      restorationId: restorationId,
      transitionDuration: AppMotion.slow,
      reverseTransitionDuration: AppMotion.medium,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (AppMotion.isReducedMotion(context)) {
          return child;
        }
        final curved = animation.drive(
          CurveTween(curve: AppMotion.emphasizedDecelerate),
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: AppMotion.routeSlideOffset,
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  /// Snappy fade-through transition for top-level / auth flow replacements.
  static CustomTransitionPage<T> fadeThrough<T>({
    required LocalKey key,
    required Widget child,
    String? name,
    Object? arguments,
    String? restorationId,
  }) {
    return CustomTransitionPage<T>(
      key: key,
      name: name,
      arguments: arguments,
      restorationId: restorationId,
      transitionDuration: AppMotion.medium,
      reverseTransitionDuration: AppMotion.fast,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (AppMotion.isReducedMotion(context)) {
          return child;
        }
        final curved = animation.drive(
          CurveTween(curve: AppMotion.standard),
        );
        return FadeTransition(opacity: curved, child: child);
      },
    );
  }
}
