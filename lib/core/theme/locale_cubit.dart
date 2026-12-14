import 'package:bloc/bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Controls the active [Locale] across the app (defaults to English `en`).
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit({Locale initialLocale = const Locale('en')})
    : super(initialLocale);

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  void setLocale(Locale locale) => emit(locale);

  void toggleLocale() {
    emit(state.languageCode == 'en' ? const Locale('id') : const Locale('en'));
  }
}
