import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_breakpoints.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/inputs/segmented_tab_switch.dart';
import 'package:flutter_blueprint/core/widgets/layout/app_header_background.dart';
import 'package:flutter_blueprint/core/widgets/layout/app_sticky_action_bottom_bar.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_switcher.dart';
import 'package:flutter_blueprint/features/home/presentation/widgets/home_layout_guide_tab.dart';
import 'package:flutter_blueprint/features/home/presentation/widgets/home_showcase_tab.dart';
import 'package:material_ui/material_ui.dart';

enum _HomeSegment { showcase, layout }

/// Layout & component showcase landing page demonstrating edge-to-edge
/// [AppHeaderBackground], [SegmentedTabSwitch], and [AppStickyActionBottomBar].
class HomePage extends StatefulWidget {
  const HomePage({
    required this.envConfig,
    required this.onOpenExample,
    super.key,
  });

  final EnvConfig envConfig;
  final VoidCallback onOpenExample;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  _HomeSegment _segment = _HomeSegment.showcase;
  int _quantity = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final headerTextColor = colorScheme.brightness == Brightness.dark
        ? colorScheme.onSurface
        : colorScheme.onPrimary;

    return AppHeaderBackground(
      style: AppHeaderStyle.brand,
      size: AppHeaderSize.compact,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space200,
                  vertical: AppSpacing.space150,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.homeHeroTitle,
                        style: context.textTheme.titleLarge?.withColor(
                          headerTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space50),
                    Text(
                      l10n.homeHeroSubtitle(env: widget.envConfig.flavor.value),
                      style: context.textTheme.bodySmall?.withColor(
                        headerTextColor.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final horizontalPadding =
                        AppBreakpoints.readableHorizontalPadding(
                          constraints.maxWidth,
                          minPadding: AppSpacing.space200,
                        );

                    return ListView(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: AppSpacing.space200,
                      ),
                      children: <Widget>[
                        SegmentedTabSwitch<_HomeSegment>(
                          options: <SegmentedTabOption<_HomeSegment>>[
                            SegmentedTabOption<_HomeSegment>(
                              value: _HomeSegment.showcase,
                              label: l10n.homeSegmentShowcase,
                            ),
                            SegmentedTabOption<_HomeSegment>(
                              value: _HomeSegment.layout,
                              label: l10n.homeSegmentLayout,
                            ),
                          ],
                          selectedValue: _segment,
                          onChanged: (next) => setState(() => _segment = next),
                        ),
                        const SizedBox(height: AppSpacing.space200),
                        AppAnimatedSwitcher(
                          alignment: Alignment.topCenter,
                          child: KeyedSubtree(
                            key: ValueKey<_HomeSegment>(_segment),
                            child: switch (_segment) {
                              _HomeSegment.showcase => HomeShowcaseTab(
                                quantity: _quantity,
                                onQuantityChanged: (value) =>
                                    setState(() => _quantity = value),
                              ),
                              _HomeSegment.layout => const HomeLayoutGuideTab(),
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: AppStickyActionBottomBar(
          label: l10n.homeStickyCta,
          onPressed: widget.onOpenExample,
        ),
      ),
    );
  }
}
