import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:flutter_blueprint/navigation/shell/main_shell_tab.dart';
import 'package:material_ui/material_ui.dart';

/// Adaptive [NavigationRail] layout for `medium` (collapsed) and `expanded`
/// (extended side rail) Material 3 window sizes.
class AppNavigationRail extends StatelessWidget {
  const AppNavigationRail({
    required this.tabs,
    required this.currentBranchIndex,
    required this.extended,
    required this.onSelectTab,
    required this.child,
    super.key,
  });

  final List<MainShellTab> tabs;
  final int currentBranchIndex;
  final bool extended;
  final ValueChanged<MainShellTab> onSelectTab;
  final Widget child;

  static const double _minExtendedWidth = 200;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final selectedPosition = tabs.indexWhere(
      (tab) => tab.index == currentBranchIndex,
    );
    final resolvedIndex = selectedPosition >= 0 ? selectedPosition : 0;

    return Scaffold(
      body: Row(
        children: <Widget>[
          NavigationRail(
            extended: extended,
            minExtendedWidth: _minExtendedWidth,
            scrollable: true,
            selectedIndex: resolvedIndex,
            labelType: extended
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            selectedLabelTextStyle: textTheme.labelLarge?.withColor(
              colorScheme.primary,
            ),
            unselectedLabelTextStyle: textTheme.labelMedium?.withColor(
              colorScheme.onSurfaceVariant,
            ),
            onDestinationSelected: (index) => onSelectTab(tabs[index]),
            destinations: <NavigationRailDestination>[
              for (final tab in tabs)
                NavigationRailDestination(
                  icon: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.space75,
                    ),
                    child: tab.inactiveIcon.svg(
                      width: AppSpacing.space300,
                      height: AppSpacing.space300,
                      excludeFromSemantics: true,
                    ),
                  ),
                  selectedIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.space75,
                    ),
                    child: tab.activeIcon.svg(
                      width: AppSpacing.space300,
                      height: AppSpacing.space300,
                      excludeFromSemantics: true,
                    ),
                  ),
                  label: Text(tab.label(l10n)),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}

@AppPreview(
  group: 'Navigation',
  name: 'Navigation Rail (Medium Collapsed)',
  size: Size(360, 480),
)
Widget previewAppNavigationRailCollapsed() {
  return AppNavigationRail(
    tabs: MainShellTab.values,
    currentBranchIndex: MainShellTab.home.index,
    extended: false,
    onSelectTab: (_) {},
    child: const SizedBox.expand(),
  );
}

@AppPreview(
  group: 'Navigation',
  name: 'Navigation Rail (Expanded Extended)',
  size: Size(520, 480),
)
Widget previewAppNavigationRailExtended() {
  return AppNavigationRail(
    tabs: MainShellTab.values,
    currentBranchIndex: MainShellTab.home.index,
    extended: true,
    onSelectTab: (_) {},
    child: const SizedBox.expand(),
  );
}
