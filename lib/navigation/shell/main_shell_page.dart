import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/widgets/layout/responsive_builder.dart';
import 'package:flutter_blueprint/navigation/shell/app_bottom_navigation_bar.dart';
import 'package:flutter_blueprint/navigation/shell/app_navigation_rail.dart';
import 'package:flutter_blueprint/navigation/shell/main_shell_tab.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Root adaptive navigation shell hosting the primary tabs (`Home`, `Architecture`, `Settings`).
///
/// Renders [AppBottomNavigationBar] on `compact` (`< 600dp`), collapsed
/// scrollable [AppNavigationRail] on `medium` (`600–839dp`), and extended
/// scrollable [AppNavigationRail] on `expanded` (`>= 840dp`).
class MainShellPage extends StatelessWidget {
  const MainShellPage({
    required this.navigationShell,
    this.role,
    this.logger,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final MainShellRole? role;
  final AppLogger? logger;

  void _onSelectTab(MainShellTab tab) {
    logger?.nav('/${tab.name}', action: 'SwitchTab');
    navigationShell.goBranch(
      tab.index,
      initialLocation: tab.index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = MainShellTab.visibleTabsForRole(role);

    return ResponsiveBuilder(
      compact: (_, _, _) => Scaffold(
        body: navigationShell,
        bottomNavigationBar: AppBottomNavigationBar(
          tabs: tabs,
          currentBranchIndex: navigationShell.currentIndex,
          onSelectTab: _onSelectTab,
        ),
      ),
      medium: (_, _, _) => AppNavigationRail(
        tabs: tabs,
        currentBranchIndex: navigationShell.currentIndex,
        extended: false,
        onSelectTab: _onSelectTab,
        child: navigationShell,
      ),
      expanded: (_, _, _) => AppNavigationRail(
        tabs: tabs,
        currentBranchIndex: navigationShell.currentIndex,
        extended: true,
        onSelectTab: _onSelectTab,
        child: navigationShell,
      ),
    );
  }
}
