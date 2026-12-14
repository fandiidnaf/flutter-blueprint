import 'package:flutter_blueprint/core/di/service_locator.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:flutter_blueprint/main_dev.dart' as app_dev;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Bootstraps dev entrypoint into 3-tab shell, opens architecture demo, and toggles theme/locale',
    (tester) async {
      await app_dev.main();
      await tester.pumpAndSettle();

      expect(find.text('Interactive Counter'), findsOneWidget);

      await tester.tap(find.text('Open Architecture Demo'));
      await tester.pumpAndSettle();
      expect(find.text('Architecture Demo'), findsOneWidget);

      await tester.tap(find.text('Settings').last);
      await tester.pumpAndSettle();
      expect(sl<ThemeModeCubit>().state, ThemeMode.light);

      await tester.tap(find.text('Switch Theme'));
      await tester.pumpAndSettle();
      expect(sl<ThemeModeCubit>().state, ThemeMode.dark);

      await tester.tap(find.text('Switch Language'));
      await tester.pumpAndSettle();
      expect(find.text('Tampilan & Bahasa'), findsOneWidget);
    },
  );
}
