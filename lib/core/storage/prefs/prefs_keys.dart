/// Centralized registry and allow-list for non-sensitive local preferences.
///
/// Only add keys here that are safe to store unencrypted in
/// `SharedPreferencesWithCache`. Tokens, device sessions, and PII belong in
/// `ISessionStore` (`flutter_secure_storage`).
abstract final class PrefsKeys {
  static const String themeMode = 'pref_theme_mode';
  static const String localeCode = 'pref_locale_code';
  static const String onboardingCompleted = 'pref_onboarding_completed';

  /// Explicit allow-list passed to `SharedPreferencesWithCacheOptions`.
  static const Set<String> allowList = <String>{
    themeMode,
    localeCode,
    onboardingCompleted,
  };
}
