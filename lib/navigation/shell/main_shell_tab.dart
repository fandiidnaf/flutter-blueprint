import 'package:flutter_blueprint/core/generated/assets.gen.dart';
import 'package:flutter_blueprint/l10n/gen/app_localizations.dart';

/// User role hook reserved for role-gated navigation.
enum MainShellRole { admin, member, guest }

/// Primary root navigation tabs hosted by `MainShellPage`.
enum MainShellTab {
  home,
  example,
  settings;

  /// Active SVG icon for the selected tab state.
  SvgGenImage get activeIcon => switch (this) {
    MainShellTab.home => Assets.icons.icHomePage,
    MainShellTab.example => Assets.icons.icFourSquares,
    MainShellTab.settings => Assets.icons.icSettings,
  };

  /// Inactive SVG icon for the default unselected state.
  SvgGenImage get inactiveIcon => switch (this) {
    MainShellTab.home => Assets.icons.icHomePageInactive,
    MainShellTab.example => Assets.icons.icFourSquares,
    MainShellTab.settings => Assets.icons.icSettings,
  };

  /// Localized tab label from [AppLocalizations].
  String label(AppLocalizations l10n) => switch (this) {
    MainShellTab.home => l10n.navHome,
    MainShellTab.example => l10n.navExample,
    MainShellTab.settings => l10n.navSettings,
  };

  /// Returns visible shell tabs for [role]. Customize per role when adding auth.
  static List<MainShellTab> visibleTabsForRole([MainShellRole? role]) {
    return MainShellTab.values;
  }
}
