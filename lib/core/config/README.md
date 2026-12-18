# `core/config`

Compile-time environment configuration, logging policy, and backend host definitions.

## Files & Responsibilities

- `api_host.dart`: Defines `ApiHost` (`main`, `auth`, `assets`).
- `env_config.dart`: Defines `AppFlavor` (`dev`, `staging`, `prod`) and `EnvConfig`. Reads `--dart-define-from-file=.config/<env>.json` via `String.fromEnvironment` / `bool.fromEnvironment`.
- `logging_config.dart`: Defines `LogOutputSink` (`console`, `developer`, `both`), `NetLogMode` (`off`, `summary`, `smallBodies`, `full`), and `LoggingConfig` per-flavor defaults with `--dart-define` overrides.

## How It Works

1. `main_dev.dart`, `main_staging.dart`, and `main_prod.dart` call `EnvConfig.fromEnvironment(fallbackFlavor: ...)`.
2. Each flavor ships safe placeholder defaults (`https://*.example.com`) and distinct `APP_ID` suffixes (`.dev`, `.staging`).
3. Pass custom overrides locally with `--dart-define-from-file=.config/<env>.json`.
