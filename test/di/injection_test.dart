import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/network/api_client.dart';
import 'package:flutter_blueprint/core/storage/prefs/prefs_storage.dart';
import 'package:flutter_blueprint/core/storage/session/session_store.dart';
import 'package:flutter_blueprint/core/theme/locale_cubit.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:flutter_blueprint/di/injection.dart';
import 'package:flutter_blueprint/features/example/domain/repository/example_repository.dart';
import 'package:flutter_blueprint/features/example/presentation/cubit/example_cubit.dart';
import 'package:flutter_blueprint/navigation/app_router.dart';
import 'package:flutter_blueprint/navigation/config/auth_session_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  test('initDependencies registers core stack, example module, and router', () async {
    final locator = GetIt.asNewInstance();
    final envConfig = EnvConfig.fromEnvironment(fallbackFlavor: AppFlavor.dev);

    await initDependencies(envConfig, locator: locator);

    expect(locator<EnvConfig>(), envConfig);
    expect(locator<ISessionStore>(), isA<InMemorySessionStore>());
    expect(locator<IPrefsStorage>(), isA<SharedPrefsStorage>());
    expect(locator<AuthSessionNotifier>(), isA<AuthSessionNotifier>());
    expect(locator<ApiClient>(), isA<ApiClient>());
    expect(locator<ThemeModeCubit>(), isA<ThemeModeCubit>());
    expect(locator<LocaleCubit>(), isA<LocaleCubit>());
    expect(locator<ExampleRepository>(), isA<ExampleRepository>());
    expect(locator<ExampleCubit>(), isA<ExampleCubit>());
    expect(locator<AppRouter>(), isA<AppRouter>());

    await locator.reset();
  });
}
