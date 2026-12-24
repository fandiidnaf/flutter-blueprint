import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/error/network_error_notifier.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/logging/buffer/app_log_buffer.dart';
import 'package:flutter_blueprint/core/logging/observers/app_user_action_tracker.dart';
import 'package:flutter_blueprint/core/network/api_client.dart';
import 'package:flutter_blueprint/core/storage/prefs/prefs_storage.dart';
import 'package:flutter_blueprint/core/storage/session/session_store.dart';
import 'package:flutter_blueprint/core/theme/locale_cubit.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:get_it/get_it.dart';

/// Registers pure core infrastructure singletons (config, logger, storage,
/// network, and theme/locale cubits) into [target].
void registerCoreModule(
  GetIt target,
  EnvConfig envConfig, {
  void Function()? onUnauthorized,
  IPrefsStorage? prefsStorage,
}) {
  target.registerSingleton<EnvConfig>(envConfig);
  target.registerLazySingleton<ILogBuffer>(
    InMemoryLogBuffer.new,
    dispose: (buffer) => buffer.clear(),
  );
  target.registerLazySingleton<AppLogger>(
    () {
      final logger = AppLogger(
        enabled: envConfig.enableLogging,
        config: envConfig.logging,
        buffer: target<ILogBuffer>(),
      );
      AppUserActionTracker.bind(logger);
      return logger;
    },
    dispose: (_) => AppUserActionTracker.unbind(),
  );
  target.registerLazySingleton<ISessionStore>(InMemorySessionStore.new);
  target.registerLazySingleton<IPrefsStorage>(
    () => prefsStorage ?? SharedPrefsStorage(logger: target<AppLogger>()),
  );
  target.registerLazySingleton<NetworkErrorNotifier>(
    NetworkErrorNotifier.new,
    dispose: (notifier) => notifier.dispose(),
  );
  target.registerLazySingleton<ApiClient>(
    () => ApiClient(
      envConfig: target<EnvConfig>(),
      sessionStore: target<ISessionStore>(),
      logger: target<AppLogger>(),
      errorNotifier: target<NetworkErrorNotifier>(),
      onUnauthorized: onUnauthorized ?? () {},
    ),
  );
  target.registerLazySingleton<ThemeModeCubit>(
    () => ThemeModeCubit(prefsStorage: target<IPrefsStorage>()),
  );
  target.registerLazySingleton<LocaleCubit>(
    () => LocaleCubit(prefsStorage: target<IPrefsStorage>()),
  );
}
