import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/generated/assets.gen.dart';
import 'package:flutter_blueprint/core/theme/app_breakpoints.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/layout/responsive_builder.dart';
import 'package:material_ui/material_ui.dart';

/// Shared adaptive Material 3 placeholder body used by scaffolded tab pages
/// so features and shell tabs do not duplicate placeholder layout code.
class TabPlaceholderView extends StatelessWidget {
  const TabPlaceholderView({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
    super.key,
  });

  final SvgGenImage icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.space200),
          children: <Widget>[
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - AppSpacing.space400).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: ResponsiveBuilder(
                  compact: (_, _, _) => _CompactPlaceholderCard(
                    icon: icon,
                    title: title,
                    subtitle: subtitle,
                    action: action,
                  ),
                  medium: (_, _, _) => _WidePlaceholderCard(
                    icon: icon,
                    title: title,
                    subtitle: subtitle,
                    action: action,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CompactPlaceholderCard extends StatelessWidget {
  const _CompactPlaceholderCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final SvgGenImage icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppBreakpoints.readableMaxWidth,
      ),
      child: Card(
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.largeBorder,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space300),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              icon.svg(
                width: AppSpacing.space600,
                height: AppSpacing.space600,
                excludeFromSemantics: true,
              ),
              const SizedBox(height: AppSpacing.space200),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.textTheme.headlineSmall?.withColor(
                    context.colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.space100),
              Text(
                subtitle,
                style: context.textTheme.bodyMedium?.withColor(
                  context.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (action != null) ...<Widget>[
                const SizedBox(height: AppSpacing.space250),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WidePlaceholderCard extends StatelessWidget {
  const _WidePlaceholderCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final SvgGenImage icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppBreakpoints.mediumMaxWidth,
      ),
      child: Card(
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.largeBorder,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space300),
          child: Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer,
                  borderRadius: AppRadius.largeBorder,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space200),
                  child: icon.svg(
                    width: AppSpacing.space600,
                    height: AppSpacing.space600,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space300),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: context.textTheme.headlineSmall?.withColor(
                          context.colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space100),
                    Text(
                      subtitle,
                      style: context.textTheme.bodyMedium?.withColor(
                        context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (action != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.space200),
                      action!,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
