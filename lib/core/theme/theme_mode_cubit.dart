import 'package:bloc/bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Controls the active [ThemeMode] across the app (defaults to Light Mode).
class ThemeModeCubit extends Cubit<ThemeMode> {
  ThemeModeCubit({ThemeMode initialMode = ThemeMode.light})
    : super(initialMode);

  void setThemeMode(ThemeMode mode) => emit(mode);

  void toggleLightDark() {
    emit(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }
}
