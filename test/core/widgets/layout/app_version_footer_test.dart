import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/widgets/layout/app_version_footer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('AppVersionFooter omits flavor suffix on prod and includes on dev', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      const Scaffold(
        body: AppVersionFooter(
          info: AppVersionInfo(
            versionName: '1.3.0',
            buildNumber: '4',
            flavor: AppFlavor.prod,
          ),
        ),
      ),
    );
    expect(find.text('Flutter Blueprint v1.3.0 (4)'), findsOneWidget);

    await pumpTestApp(
      tester,
      const Scaffold(
        body: AppVersionFooter(
          info: AppVersionInfo(
            versionName: '1.3.0',
            buildNumber: '4',
            flavor: AppFlavor.dev,
          ),
        ),
      ),
    );
    expect(find.text('Flutter Blueprint v1.3.0 (4) · dev'), findsOneWidget);

    await pumpTestApp(
      tester,
      const Scaffold(
        body: AppVersionFooter(
          info: AppVersionInfo(
            versionName: '   ',
            buildNumber: '4',
            flavor: AppFlavor.dev,
          ),
        ),
      ),
    );
    expect(find.byType(Text), findsNothing);
  });
}
