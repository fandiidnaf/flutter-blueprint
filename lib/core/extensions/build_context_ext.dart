import 'package:flutter_blueprint/core/theme/app_breakpoints.dart';
import 'package:flutter_blueprint/core/theme/app_extended_colors.dart';
import 'package:flutter_blueprint/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Concise Material 3 theme, responsive window size, and localization accessors on [BuildContext].
extension BuildContextExt on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => theme.textTheme;
  ColorScheme get colorScheme => theme.colorScheme;
  AppExtendedColors get extendedColors =>
      theme.extension<AppExtendedColors>() ??
      (theme.brightness == Brightness.dark
          ? AppExtendedColors.dark
          : AppExtendedColors.light);
  AppLocalizations get l10n => AppLocalizations.of(this);

  Size get screenSize => MediaQuery.sizeOf(this);
  AppWindowSize get windowSize =>
      AppWindowSize.fromDimensions(screenSize.width, screenSize.height);
  bool get isCompact => windowSize == AppWindowSize.compact;
  bool get isMedium => windowSize == AppWindowSize.medium;
  bool get isExpanded => windowSize == AppWindowSize.expanded;
  bool get isLandscape =>
      MediaQuery.orientationOf(this) == Orientation.landscape;
  bool get isCompactHeight =>
      screenSize.height < AppBreakpoints.compactMaxHeight;
}
