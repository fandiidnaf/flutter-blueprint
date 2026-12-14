import 'package:flutter/widget_previews.dart';
import 'package:flutter_blueprint/core/theme/app_theme.dart';
import 'package:flutter_blueprint/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Applies [AppTheme.light] or [AppTheme.dark] based on the preview's active
/// platform brightness and provides a [Material] surface ancestor.
final class AppPreviewThemeData extends PreviewThemeData {
  const AppPreviewThemeData();

  @override
  Widget apply(BuildContext context, Widget child) {
    final brightness = MediaQuery.platformBrightnessOf(context);
    final themeData =
        brightness == Brightness.dark ? AppTheme.dark() : AppTheme.light();

    return Theme(
      data: themeData,
      child: Material(
        color: themeData.scaffoldBackgroundColor,
        child: child,
      ),
    );
  }
}

/// Default theme callback for [AppPreview].
PreviewThemeData appPreviewTheme() => const AppPreviewThemeData();

/// English localization configuration for [AppPreview] (default).
PreviewLocalizationsData appPreviewLocalizationsEn() =>
    const PreviewLocalizationsData(
      locale: Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );

/// Indonesian localization configuration for [AppPreview].
PreviewLocalizationsData appPreviewLocalizationsId() =>
    const PreviewLocalizationsData(
      locale: Locale('id'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );

/// Default widget wrapper matching the app root's text-scale clamping.
Widget appPreviewWrapper(Widget child) {
  return MediaQuery.withClampedTextScaling(
    minScaleFactor: 0.85,
    maxScaleFactor: 2.0,
    child: child,
  );
}

/// Standard Flutter Widget Preview annotation preconfigured with Material 3
/// theming ([AppTheme]), English/Indonesian localizations ([AppLocalizations]),
/// and root text-scaling bounds (`0.85`–`2.0`).
final class AppPreview extends Preview {
  const AppPreview({
    super.group,
    super.name,
    super.size,
    super.textScaleFactor,
    super.brightness,
    super.wrapper,
    super.theme,
    super.localizations,
    this.locale,
  });

  /// Preferred preview locale (`Locale('en')` or `Locale('id')`).
  /// Defaults to English (`en`) when [localizations] is omitted.
  final Locale? locale;

  @override
  Preview transform() {
    final builder = super.transform().toBuilder()
      ..theme ??= appPreviewTheme
      ..localizations ??= switch (locale?.languageCode) {
        'id' => appPreviewLocalizationsId,
        _ => appPreviewLocalizationsEn,
      };

    builder.addWrapper(appPreviewWrapper);
    return builder.build();
  }
}
