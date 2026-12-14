import 'dart:ui';

import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_switcher.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:flutter_blueprint/navigation/shell/main_shell_tab.dart';
import 'package:material_ui/material_ui.dart';

/// Custom Material 3-aligned bottom navigation bar for compact screens.
class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    required this.tabs,
    required this.currentBranchIndex,
    required this.onSelectTab,
    super.key,
  });

  final List<MainShellTab> tabs;
  final int currentBranchIndex;
  final ValueChanged<MainShellTab> onSelectTab;

  static const double _indicatorHeight = 3;
  static const double _shadowBlurRadius = 18.7;
  static const double _shadowSpreadRadius = 3;
  static const double _shadowOffsetY = -4;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.12),
            offset: const Offset(0, _shadowOffsetY),
            blurRadius: _shadowBlurRadius,
            spreadRadius: _shadowSpreadRadius,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space200),
          child: Semantics(
            role: SemanticsRole.tabBar,
            explicitChildNodes: true,
            container: true,
            child: Row(
              children: <Widget>[
                for (var i = 0; i < tabs.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: AppSpacing.space100),
                  Expanded(
                    child: _AppBottomNavItem(
                      tab: tabs[i],
                      label: tabs[i].label(l10n),
                      tabIndex: i,
                      tabCount: tabs.length,
                      isSelected: tabs[i].index == currentBranchIndex,
                      indicatorHeight: _indicatorHeight,
                      onTap: () => onSelectTab(tabs[i]),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppBottomNavItem extends StatelessWidget {
  const _AppBottomNavItem({
    required this.tab,
    required this.label,
    required this.tabIndex,
    required this.tabCount,
    required this.isSelected,
    required this.indicatorHeight,
    required this.onTap,
  });

  final MainShellTab tab;
  final String label;
  final int tabIndex;
  final int tabCount;
  final bool isSelected;
  final double indicatorHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final materialLocalizations = MaterialLocalizations.of(context);
    final motionDuration = AppMotion.resolveDuration(context, AppMotion.fast);
    final indicatorColor =
        isSelected ? colorScheme.primary : Colors.transparent;
    final labelStyle = isSelected
        ? textTheme.labelLarge?.withColor(colorScheme.primary)
        : textTheme.labelMedium?.withColor(colorScheme.onSurfaceVariant);

    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.tab,
        selected: isSelected,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: kMinInteractiveDimension,
            minHeight: kMinInteractiveDimension,
          ),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                AnimatedContainer(
                  duration: motionDuration,
                  curve: AppMotion.standard,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: indicatorColor,
                        width: indicatorHeight,
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.only(
                    top: AppSpacing.space200,
                    bottom: AppSpacing.space100,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AppAnimatedSwitcher(
                        duration: AppMotion.fast,
                        style: AppSwitcherStyle.fadeScale,
                        child: KeyedSubtree(
                          key: ValueKey<bool>(isSelected),
                          child: (isSelected ? tab.activeIcon : tab.inactiveIcon)
                              .svg(
                                width: AppSpacing.space300,
                                height: AppSpacing.space300,
                                excludeFromSemantics: true,
                              ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space50),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AnimatedDefaultTextStyle(
                          duration: motionDuration,
                          curve: AppMotion.standard,
                          style: labelStyle ?? DefaultTextStyle.of(context).style,
                          child: Text(
                            label,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  label: materialLocalizations.tabLabel(
                    tabIndex: tabIndex + 1,
                    tabCount: tabCount,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@AppPreview(
  group: 'Navigation',
  name: 'Bottom Navigation Bar (Home Active)',
  size: Size(412, 88),
)
Widget previewAppBottomNavigationBar() {
  return AppBottomNavigationBar(
    tabs: MainShellTab.values,
    currentBranchIndex: MainShellTab.home.index,
    onSelectTab: (_) {},
  );
}
