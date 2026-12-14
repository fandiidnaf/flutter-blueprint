import 'package:flutter_blueprint/app.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';

Future<void> main() async {
  await bootstrapApp(
    EnvConfig.fromEnvironment(fallbackFlavor: AppFlavor.staging),
  );
}
