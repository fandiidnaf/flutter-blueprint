import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/di/service_locator.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/logging/observers/app_bloc_observer.dart';
import 'package:flutter_blueprint/core/theme/app_theme.dart';
import 'package:flutter_blueprint/core/theme/locale_cubit.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:flutter_blueprint/di/injection.dart';
import 'package:flutter_blueprint/l10n/gen/app_localizations.dart';
import 'package:flutter_blueprint/navigation/app_router.dart';
import 'package:material_ui/material_ui.dart';

/// Initializes core dependencies, enables edge-to-edge system UI, and launches [BlueprintApp].
Future<void> bootstrapApp(EnvConfig envConfig) async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await sl.reset();
  await initDependencies(envConfig);

  final logger = sl<AppLogger>();
  Bloc.observer = AppBlocObserver(logger: logger);

  final previousFlutterErrorHandler = FlutterError.onError;
  FlutterError.onError = (details) {
    logger.fatal(
      'FlutterError: ${details.exceptionAsString()}',
      tag: 'FLUTTER',
      error: details.exception,
      stackTrace: details.stack,
    );
    previousFlutterErrorHandler?.call(details);
  };

  final previousPlatformErrorHandler = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.fatal(
      'Uncaught platform error: $error',
      tag: 'PLATFORM',
      error: error,
      stackTrace: stackTrace,
    );
    return previousPlatformErrorHandler?.call(error, stackTrace) ?? false;
  };

  runApp(
    BlueprintApp(
      appRouter: sl<AppRouter>(),
      themeModeCubit: sl<ThemeModeCubit>(),
      localeCubit: sl<LocaleCubit>(),
    ),
  );
}

/// Root Material 3 widget configuring routing, Light/Dark themes, edge-to-edge
/// system bar styling, and l10n.
class BlueprintApp extends StatelessWidget {
  const BlueprintApp({
    required this.appRouter,
    required this.themeModeCubit,
    required this.localeCubit,
    super.key,
  });

  final AppRouter appRouter;
  final ThemeModeCubit themeModeCubit;
  final LocaleCubit localeCubit;

  Brightness _resolveBrightness(BuildContext context, ThemeMode themeMode) {
    return switch (themeMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => MediaQuery.platformBrightnessOf(context),
    };
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ThemeModeCubit>.value(value: themeModeCubit),
        BlocProvider<LocaleCubit>.value(value: localeCubit),
      ],
      child: BlocBuilder<ThemeModeCubit, ThemeMode>(
        builder: (context, themeMode) {
          final overlayStyle = AppTheme.systemOverlayStyleFor(
            _resolveBrightness(context, themeMode),
          );

          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: overlayStyle,
                child: GestureDetector(
                  excludeFromSemantics: true,
                  onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                  behavior: HitTestBehavior.translucent,
                  child: MaterialApp.router(
                    onGenerateTitle: (context) =>
                        AppLocalizations.of(context).appTitle,
                    debugShowCheckedModeBanner: false,
                    theme: AppTheme.light(),
                    darkTheme: AppTheme.dark(),
                    themeMode: themeMode,
                    locale: locale,
                    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                      AppLocalizations.delegate,
                      ...GlobalMaterialLocalizations.delegates,
                    ],
                    supportedLocales: AppLocalizations.supportedLocales,
                    routerConfig: appRouter.router,
                    builder: (context, child) {
                      return MediaQuery.withClampedTextScaling(
                        minScaleFactor: 0.85,
                        maxScaleFactor: 2.0,
                        child: child ?? const SizedBox.shrink(),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
