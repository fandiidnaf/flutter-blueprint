import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter_blueprint/core/storage/prefs/prefs_keys.dart';
import 'package:flutter_blueprint/core/storage/prefs/prefs_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Controls the active [ThemeMode] across the app (defaults to Light Mode).
///
/// When [prefsStorage] is provided and initialized, hydrates the initial mode
/// synchronously and persists every update under [PrefsKeys.themeMode].
class ThemeModeCubit extends Cubit<ThemeMode> {
  ThemeModeCubit({
    IPrefsStorage? prefsStorage,
    ThemeMode initialMode = ThemeMode.light,
  }) : _prefsStorage = prefsStorage,
       super(_readInitialMode(prefsStorage, initialMode));

  final IPrefsStorage? _prefsStorage;

  static ThemeMode _readInitialMode(
    IPrefsStorage? prefsStorage,
    ThemeMode fallback,
  ) {
    final stored = prefsStorage?.getString(PrefsKeys.themeMode);
    if (stored == null) return fallback;
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => fallback,
    };
  }

  void setThemeMode(ThemeMode mode) {
    emit(mode);
    final prefs = _prefsStorage;
    if (prefs != null) {
      unawaited(prefs.setString(PrefsKeys.themeMode, mode.name));
    }
  }

  void toggleLightDark() {
    setThemeMode(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }
}
