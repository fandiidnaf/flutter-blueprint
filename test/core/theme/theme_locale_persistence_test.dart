import 'package:flutter_blueprint/core/storage/prefs/prefs_keys.dart';
import 'package:flutter_blueprint/core/storage/prefs/prefs_storage.dart';
import 'package:flutter_blueprint/core/theme/locale_cubit.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ThemeModeCubit persistence', () {
    test('hydrates stored mode and persists updates', () async {
      final prefs = InMemoryPrefsStorage();
      await prefs.setString(PrefsKeys.themeMode, 'dark');

      final cubit = ThemeModeCubit(prefsStorage: prefs);
      expect(cubit.state, ThemeMode.dark);

      cubit.setThemeMode(ThemeMode.system);
      expect(cubit.state, ThemeMode.system);
      expect(prefs.getString(PrefsKeys.themeMode), 'system');

      cubit.toggleLightDark();
      expect(cubit.state, ThemeMode.dark);
      expect(prefs.getString(PrefsKeys.themeMode), 'dark');

      await cubit.close();
    });

    test('falls back to initialMode on unknown stored value', () async {
      final prefs = InMemoryPrefsStorage();
      await prefs.setString(PrefsKeys.themeMode, 'invalid');

      final cubit = ThemeModeCubit(prefsStorage: prefs);
      expect(cubit.state, ThemeMode.light);

      await cubit.close();
    });
  });

  group('LocaleCubit persistence', () {
    test('hydrates stored supported locale and persists updates', () async {
      final prefs = InMemoryPrefsStorage();
      await prefs.setString(PrefsKeys.localeCode, 'id');

      final cubit = LocaleCubit(prefsStorage: prefs);
      expect(cubit.state, const Locale('id'));

      cubit.toggleLocale();
      expect(cubit.state, const Locale('en'));
      expect(prefs.getString(PrefsKeys.localeCode), 'en');

      cubit.setLocale(const Locale('id'));
      expect(prefs.getString(PrefsKeys.localeCode), 'id');

      await cubit.close();
    });

    test('falls back to initialLocale on unsupported stored code', () async {
      final prefs = InMemoryPrefsStorage();
      await prefs.setString(PrefsKeys.localeCode, 'fr');

      final cubit = LocaleCubit(prefsStorage: prefs);
      expect(cubit.state, const Locale('en'));

      await cubit.close();
    });
  });
}
