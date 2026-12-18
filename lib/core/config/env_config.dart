import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/config/api_host.dart';
import 'package:flutter_blueprint/core/config/logging_config.dart';

/// Supported application environment flavors.
enum AppFlavor {
  dev('dev'),
  staging('staging'),
  prod('prod');

  const AppFlavor(this.value);

  /// String identifier matching `--flavor` and `ENV` dart-define.
  final String value;

  static AppFlavor fromString(String raw, {required AppFlavor fallback}) {
    for (final flavor in AppFlavor.values) {
      if (flavor.value == raw.toLowerCase().trim()) {
        return flavor;
      }
    }
    return fallback;
  }
}

/// Compile-time environment configuration supplied via `--dart-define-from-file`.
class EnvConfig extends Equatable {
  const EnvConfig({
    required this.flavor,
    required this.appId,
    required this.hostUrls,
    required this.enableLogging,
    this.logging = const LoggingConfig.devDefaults(),
  });

  /// Builds [EnvConfig] from `--dart-define` values with safe per-flavor defaults.
  factory EnvConfig.fromEnvironment({required AppFlavor fallbackFlavor}) {
    const rawEnv = String.fromEnvironment('ENV');
    final flavor = rawEnv.isEmpty
        ? fallbackFlavor
        : AppFlavor.fromString(rawEnv, fallback: fallbackFlavor);

    final defaults = _defaultFor(flavor);

    const appIdDefine = String.fromEnvironment('APP_ID');
    const mainUrlDefine = String.fromEnvironment('MAIN_BASE_URL');
    const authUrlDefine = String.fromEnvironment('AUTH_BASE_URL');
    const assetsUrlDefine = String.fromEnvironment('ASSETS_BASE_URL');

    final enableLogging = const bool.hasEnvironment('ENABLE_LOGGING')
        ? const bool.fromEnvironment('ENABLE_LOGGING')
        : flavor != AppFlavor.prod;

    return EnvConfig(
      flavor: flavor,
      appId: appIdDefine.isNotEmpty ? appIdDefine : defaults.appId,
      hostUrls: <ApiHost, String>{
        ApiHost.main: mainUrlDefine.isNotEmpty
            ? mainUrlDefine
            : defaults.hostUrls[ApiHost.main]!,
        ApiHost.auth: authUrlDefine.isNotEmpty
            ? authUrlDefine
            : defaults.hostUrls[ApiHost.auth]!,
        ApiHost.assets: assetsUrlDefine.isNotEmpty
            ? assetsUrlDefine
            : defaults.hostUrls[ApiHost.assets]!,
      },
      enableLogging: enableLogging,
      logging: LoggingConfig.fromEnvironment(
        defaults: defaults.logging,
        enableLogging: enableLogging,
      ),
    );
  }

  final AppFlavor flavor;
  final String appId;
  final Map<ApiHost, String> hostUrls;
  final bool enableLogging;
  final LoggingConfig logging;

  bool get isProd => flavor == AppFlavor.prod;

  /// Resolves the base URL configured for [host].
  String baseUrlFor(ApiHost host) => hostUrls[host]!;

  static const Map<ApiHost, String> _devHostUrls = <ApiHost, String>{
    ApiHost.main: 'https://dev-api.example.com',
    ApiHost.auth: 'https://dev-auth.example.com',
    ApiHost.assets: 'https://dev-assets.example.com',
  };

  static const Map<ApiHost, String> _stagingHostUrls = <ApiHost, String>{
    ApiHost.main: 'https://staging-api.example.com',
    ApiHost.auth: 'https://staging-auth.example.com',
    ApiHost.assets: 'https://staging-assets.example.com',
  };

  static const Map<ApiHost, String> _prodHostUrls = <ApiHost, String>{
    ApiHost.main: 'https://api.example.com',
    ApiHost.auth: 'https://auth.example.com',
    ApiHost.assets: 'https://assets.example.com',
  };

  static EnvConfig _defaultFor(AppFlavor flavor) {
    switch (flavor) {
      case AppFlavor.dev:
        return const EnvConfig(
          flavor: AppFlavor.dev,
          appId: 'dev.blueprint.app.flutter_blueprint.dev',
          hostUrls: _devHostUrls,
          enableLogging: true,
          logging: LoggingConfig.devDefaults(),
        );
      case AppFlavor.staging:
        return const EnvConfig(
          flavor: AppFlavor.staging,
          appId: 'dev.blueprint.app.flutter_blueprint.staging',
          hostUrls: _stagingHostUrls,
          enableLogging: true,
          logging: LoggingConfig.stagingDefaults(),
        );
      case AppFlavor.prod:
        return const EnvConfig(
          flavor: AppFlavor.prod,
          appId: 'dev.blueprint.app.flutter_blueprint',
          hostUrls: _prodHostUrls,
          enableLogging: false,
          logging: LoggingConfig.prodDefaults(),
        );
    }
  }

  @override
  List<Object?> get props => <Object?>[
    flavor,
    appId,
    hostUrls,
    enableLogging,
    logging,
  ];
}
