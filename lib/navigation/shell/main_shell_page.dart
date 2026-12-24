import 'dart:async';

import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/widgets/layout/responsive_builder.dart';
import 'package:flutter_blueprint/core/widgets/overlays/app_exit_confirmation_dialog.dart';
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
///
/// Intercepts system Back presses when at the shell root: navigates back to the
/// Home tab if on another tab, otherwise displays [showAppExitConfirmationDialog].
class MainShellPage extends StatefulWidget {
  const MainShellPage({
    required this.navigationShell,
    this.role,
    this.logger,
    this.isExitConfirmationEnabled,
    this.onConfirmExit,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final MainShellRole? role;
  final AppLogger? logger;
  final bool Function()? isExitConfirmationEnabled;
  final VoidCallback? onConfirmExit;

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  bool _isExitDialogOpen = false;

  void _onSelectTab(MainShellTab tab) {
    widget.logger?.nav('/${tab.name}', action: 'SwitchTab');
    widget.navigationShell.goBranch(
      tab.index,
      initialLocation: tab.index == widget.navigationShell.currentIndex,
    );
  }

  bool _shouldInterceptBack(BuildContext context) {
    final enabled = widget.isExitConfirmationEnabled?.call() ?? true;
    if (!enabled) return false;

    final canPopRoute = ModalRoute.of(context)?.canPop ?? false;
    if (canPopRoute) return false;

    return true;
  }

  void _handlePopInvoked(bool didPop, Object? result) {
    if (didPop || !mounted || _isExitDialogOpen) return;

    final visibleTabs = MainShellTab.visibleTabsForRole(widget.role);
    final homeTab = visibleTabs.contains(MainShellTab.home)
        ? MainShellTab.home
        : (visibleTabs.isNotEmpty ? visibleTabs.first : null);
    if (homeTab != null &&
        widget.navigationShell.currentIndex != homeTab.index) {
      _onSelectTab(homeTab);
      return;
    }

    unawaited(_openExitConfirmationDialog());
  }

  Future<void> _openExitConfirmationDialog() async {
    _isExitDialogOpen = true;
    try {
      await showAppExitConfirmationDialog(
        context,
        onConfirmExit: widget.onConfirmExit,
      );
    } finally {
      if (mounted) {
        _isExitDialogOpen = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = MainShellTab.visibleTabsForRole(widget.role);

    return PopScope(
      canPop: !_shouldInterceptBack(context),
      onPopInvokedWithResult: _handlePopInvoked,
      child: ResponsiveBuilder(
        compact: (_, _, _) => Scaffold(
          body: widget.navigationShell,
          bottomNavigationBar: AppBottomNavigationBar(
            tabs: tabs,
            currentBranchIndex: widget.navigationShell.currentIndex,
            onSelectTab: _onSelectTab,
          ),
        ),
        medium: (_, _, _) => AppNavigationRail(
          tabs: tabs,
          currentBranchIndex: widget.navigationShell.currentIndex,
          extended: false,
          onSelectTab: _onSelectTab,
          child: widget.navigationShell,
        ),
        expanded: (_, _, _) => AppNavigationRail(
          tabs: tabs,
          currentBranchIndex: widget.navigationShell.currentIndex,
          extended: true,
          onSelectTab: _onSelectTab,
          child: widget.navigationShell,
        ),
      ),
    );
  }
}
