import 'package:flutter_blueprint/core/theme/locale_cubit.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:flutter_blueprint/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('SettingsPage toggles theme and locale and passes a11y', (
    tester,
  ) async {
    final themeCubit = ThemeModeCubit();
    final localeCubit = LocaleCubit();
    addTearDown(themeCubit.close);
    addTearDown(localeCubit.close);

    var returnedHome = false;

    await pumpTestApp(
      tester,
      SettingsPage(onOpenShowcase: () => returnedHome = true),
      themeModeCubit: themeCubit,
      localeCubit: localeCubit,
    );

    await tester.tap(find.text('Switch Theme'));
    await tester.pumpAndSettle();
    expect(themeCubit.state, ThemeMode.dark);

    await tester.tap(find.text('Switch Language'));
    await tester.pumpAndSettle();
    expect(localeCubit.state, const Locale('id'));
    expect(find.text('Tampilan & Bahasa'), findsNWidgets(2));

    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pump();
    expect(returnedHome, isTrue);

    await expectAccessibilityGuidelines(tester, checkContrast: true);
  });
}
