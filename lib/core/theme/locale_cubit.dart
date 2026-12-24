import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter_blueprint/core/storage/prefs/prefs_keys.dart';
import 'package:flutter_blueprint/core/storage/prefs/prefs_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Controls the active [Locale] across the app (defaults to English `en`).
///
/// When [prefsStorage] is provided and initialized, hydrates the initial locale
/// synchronously and persists every update under [PrefsKeys.localeCode].
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit({
    IPrefsStorage? prefsStorage,
    Locale initialLocale = const Locale('en'),
  }) : _prefsStorage = prefsStorage,
       super(_readInitialLocale(prefsStorage, initialLocale));

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  final IPrefsStorage? _prefsStorage;

  static Locale _readInitialLocale(
    IPrefsStorage? prefsStorage,
    Locale fallback,
  ) {
    final stored = prefsStorage?.getString(PrefsKeys.localeCode);
    if (stored == null) return fallback;
    for (final locale in supportedLocales) {
      if (locale.languageCode == stored) return locale;
    }
    return fallback;
  }

  void setLocale(Locale locale) {
    emit(locale);
    final prefs = _prefsStorage;
    if (prefs != null) {
      unawaited(prefs.setString(PrefsKeys.localeCode, locale.languageCode));
    }
  }

  void toggleLocale() {
    setLocale(
      state.languageCode == 'en' ? const Locale('id') : const Locale('en'),
    );
  }
}
