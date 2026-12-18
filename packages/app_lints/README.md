# `app_lints`

Native Dart `analysis_server_plugin` enforcing flutter_blueprint architecture, Material 3 tokens, localization, routing, observability logging, async Bloc/Cubit emit safety, and responsive UI/form guardrails (`18` rules total).

## Verification

```bash
cd packages/app_lints
fvm dart pub get
fvm dart analyze
fvm dart test
```
