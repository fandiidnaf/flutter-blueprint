import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_empty_view.dart';
import 'package:material_ui/material_ui.dart';

/// Layout reference tab explaining edge-to-edge, SafeArea, and adaptive shells.
class HomeLayoutGuideTab extends StatelessWidget {
  const HomeLayoutGuideTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          color: colorScheme.surfaceContainerLow,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.mediumBorder,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.homeLayoutSectionTitle,
                    style: context.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.space100),
                Text(
                  l10n.homeLayoutSectionBody,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space200),
        AppEmptyView(
          scrollable: false,
          illustrationHeight: 120,
          title: l10n.homeSegmentLayout,
          subtitle: l10n.homeHeroSubtitle(env: l10n.appTitle),
        ),
      ],
    );
  }
}
