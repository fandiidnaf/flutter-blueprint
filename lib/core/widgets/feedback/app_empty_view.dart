import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/generated/assets.gen.dart';
import 'package:flutter_blueprint/core/theme/app_breakpoints.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Shared empty-state view centered within [AppBreakpoints.readableMaxWidth].
///
/// Uses [Assets.illustrations.empty] by default (marked decorative via
/// `excludeFromSemantics: true`) with optional [title], [subtitle], and
/// [button]. Keeps [scrollable] enabled by default so parent [RefreshIndicator]
/// widgets can pull to refresh even when empty.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    this.title,
    this.subtitle,
    this.button,
    this.illustration,
    this.illustrationHeight = _defaultIllustrationHeight,
    this.scrollable = true,
    super.key,
  });

  final String? title;
  final String? subtitle;
  final Widget? button;
  final SvgGenImage? illustration;
  final double illustrationHeight;
  final bool scrollable;

  static const double _defaultIllustrationHeight = 160;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    final resolvedTitle = title?.trim() ?? '';
    final resolvedSubtitle = subtitle?.trim() ?? '';
    final hasTitle = resolvedTitle.isNotEmpty;
    final hasSubtitle = resolvedSubtitle.isNotEmpty;

    final items = <Widget>[
      (illustration ?? Assets.illustrations.empty).svg(
        height: illustrationHeight,
        excludeFromSemantics: true,
      ),
      if (hasTitle) ...<Widget>[
        const SizedBox(height: AppSpacing.space200),
        Semantics(
          header: true,
          child: Text(
            resolvedTitle,
            style: context.textTheme.titleMedium?.withColor(
              colorScheme.primary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
      if (hasSubtitle) ...<Widget>[
        SizedBox(height: hasTitle ? AppSpacing.space100 : AppSpacing.space200),
        Text(
          resolvedSubtitle,
          style: context.textTheme.bodyMedium?.withColor(
            extendedColors.onBackground,
          ),
          textAlign: TextAlign.center,
        ),
      ],
      if (button != null) ...<Widget>[
        const SizedBox(height: AppSpacing.space300),
        button!,
      ],
    ];

    if (!scrollable) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space300,
            vertical: AppSpacing.space400,
          ),
          child: Semantics(
            container: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.readableMaxWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = AppBreakpoints.readableHorizontalPadding(
          constraints.maxWidth,
          minPadding: AppSpacing.space300,
        );
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: AppSpacing.space400,
          ),
          children: items,
        );
      },
    );
  }
}
