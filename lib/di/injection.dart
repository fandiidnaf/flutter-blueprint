import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/di/core_module.dart';
import 'package:flutter_blueprint/core/di/service_locator.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/storage/session_store.dart';
import 'package:flutter_blueprint/features/example/di/example_module.dart';
import 'package:flutter_blueprint/navigation/app_router.dart';
import 'package:flutter_blueprint/navigation/config/auth_session_notifier.dart';
import 'package:get_it/get_it.dart';

/// Application-level GetIt composition root assembling core infrastructure,
/// feature modules, and navigation.
Future<void> initDependencies(EnvConfig envConfig, {GetIt? locator}) async {
  final target = locator ?? sl;

  registerCoreModule(
    target,
    envConfig,
    onUnauthorized: () {
      target<AuthSessionNotifier>().markUnauthenticated();
    },
  );

  target.registerLazySingleton<AuthSessionNotifier>(
    () => AuthSessionNotifier(sessionStore: target<ISessionStore>()),
  );

  registerExampleModule(target);

  target.registerLazySingleton<AppRouter>(
    () => AppRouter(
      authSessionNotifier: target<AuthSessionNotifier>(),
      envConfig: target<EnvConfig>(),
      logger: target<AppLogger>(),
    ),
  );
}
