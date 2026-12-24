import 'package:flutter_blueprint/core/storage/prefs/prefs_keys.dart';
import 'package:flutter_blueprint/core/storage/prefs/prefs_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InMemoryPrefsStorage', () {
    test('stores, reads, removes, and clears typed values', () async {
      final prefs = InMemoryPrefsStorage();
      await prefs.init();

      await prefs.setString(PrefsKeys.themeMode, 'dark');
      await prefs.setBool(PrefsKeys.onboardingCompleted, true);
      await prefs.setInt('count', 42);
      await prefs.setStringList('tags', <String>['a', 'b']);

      expect(prefs.getString(PrefsKeys.themeMode), 'dark');
      expect(prefs.getBool(PrefsKeys.onboardingCompleted), isTrue);
      expect(prefs.getInt('count'), 42);
      expect(prefs.getStringList('tags'), <String>['a', 'b']);

      await prefs.remove('count');
      expect(prefs.getInt('count'), isNull);

      await prefs.clear();
      expect(prefs.getString(PrefsKeys.themeMode), isNull);
    });
  });

  group('SharedPrefsStorage fallback', () {
    test('memoizes concurrent init calls and falls back safely in unit tests', () async {
      final prefs = SharedPrefsStorage();

      await Future.wait<void>(<Future<void>>[prefs.init(), prefs.init()]);
      await prefs.setString(PrefsKeys.localeCode, 'id');

      expect(prefs.getString(PrefsKeys.localeCode), 'id');
    });
  });
}
