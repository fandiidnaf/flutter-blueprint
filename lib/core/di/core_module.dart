import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/network/api_client.dart';
import 'package:flutter_blueprint/core/storage/session_store.dart';
import 'package:flutter_blueprint/core/theme/locale_cubit.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:flutter_blueprint/core/utils/app_logger.dart';
import 'package:get_it/get_it.dart';

/// Registers pure core infrastructure singletons (config, logger, storage,
/// network, and theme/locale cubits) into [target].
void registerCoreModule(
  GetIt target,
  EnvConfig envConfig, {
  void Function()? onUnauthorized,
}) {
  target.registerSingleton<EnvConfig>(envConfig);
  target.registerLazySingleton<AppLogger>(
    () => AppLogger(enabled: envConfig.enableLogging),
  );
  target.registerLazySingleton<ISessionStore>(InMemorySessionStore.new);
  target.registerLazySingleton<ApiClient>(
    () => ApiClient(
      envConfig: target<EnvConfig>(),
      sessionStore: target<ISessionStore>(),
      logger: target<AppLogger>(),
      onUnauthorized: onUnauthorized ?? () {},
    ),
  );
  target.registerLazySingleton<ThemeModeCubit>(ThemeModeCubit.new);
  target.registerLazySingleton<LocaleCubit>(LocaleCubit.new);
}
