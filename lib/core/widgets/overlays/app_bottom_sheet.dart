import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_breakpoints.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic top-border accent tone for [AppBottomSheet].
enum AppBottomSheetTone {
  /// Accent secondary (`colorScheme.secondary`).
  secondary,

  /// Brand primary (`colorScheme.primary`) for informational sheets.
  primary,

  /// Caution amber (`extendedColors.warning`) for warning prompts.
  warning,

  /// Destructive red (`colorScheme.error`) for high-risk actions.
  danger,
}

/// Opens a standardized Material 3 modal bottom sheet wrapped with
/// transparent sheet background, responsive scroll control, and optional
/// [routeName] for `AppRouteObserver` tracking.
///
/// Always prefer [showAppBottomSheet] (or [showAppSelectionBottomSheet]) over
/// calling `showModalBottomSheet` directly inside features or navigation.
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? routeName,
  bool isDismissible = true,
  bool enableDrag = true,
  bool isScrollControlled = true,
  bool useSafeArea = true,
  bool useRootNavigator = false,
  Color? barrierColor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: barrierColor ?? context.colorScheme.scrim,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    useRootNavigator: useRootNavigator,
    routeSettings: routeName == null ? null : RouteSettings(name: routeName),
    builder: builder,
  );
}

/// Standardized Material 3 modal bottom sheet shell (`16dp` top radius, `4dp`
/// top accent border, header with close button, divider, and flexible
/// scroll-safe body).
class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    required this.title,
    required this.body,
    this.subtitle,
    this.subtitleWidget,
    this.headerTrailing,
    this.footer,
    this.tone = AppBottomSheetTone.secondary,
    this.showCloseButton = true,
    this.showDivider = true,
    this.dividerColor,
    this.maxWidth = AppBreakpoints.readableMaxWidth,
    this.maxHeightFactor = 0.88,
    this.contentPadding = const EdgeInsets.fromLTRB(
      AppSpacing.space200,
      AppSpacing.space250,
      AppSpacing.space200,
      AppSpacing.space300,
    ),
    this.bodySpacing = AppSpacing.space150,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Widget? headerTrailing;
  final Widget body;
  final Widget? footer;
  final AppBottomSheetTone tone;
  final bool showCloseButton;
  final bool showDivider;
  final Color? dividerColor;
  final double maxWidth;
  final double maxHeightFactor;
  final EdgeInsetsGeometry contentPadding;
  final double bodySpacing;

  Color _resolveAccentColor(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    return switch (tone) {
      AppBottomSheetTone.secondary => colorScheme.secondary,
      AppBottomSheetTone.primary => colorScheme.primary,
      AppBottomSheetTone.warning => extendedColors.warning,
      AppBottomSheetTone.danger => colorScheme.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final maxHeight = MediaQuery.sizeOf(context).height * maxHeightFactor;
    final keyboardBottom = MediaQuery.viewInsetsOf(context).bottom;
    final resolvedSubtitle =
        subtitleWidget ??
        (subtitle == null
            ? null
            : Text(
                subtitle!,
                style: context.textTheme.bodySmall?.withColor(
                  extendedColors.textSecondary,
                ),
              ));

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardBottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: extendedColors.background,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.large),
            ),
            border: Border(
              top: BorderSide(color: _resolveAccentColor(context), width: 4),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.14),
                blurRadius: 12,
                offset: Offset.zero,
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.large),
            ),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: contentPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Semantics(
                                header: true,
                                child: Text(
                                  title,
                                  style: context.textTheme.titleMedium
                                      ?.withColor(extendedColors.onBackground),
                                ),
                              ),
                              if (resolvedSubtitle != null) ...<Widget>[
                                const SizedBox(height: AppSpacing.space50),
                                resolvedSubtitle,
                              ],
                            ],
                          ),
                        ),
                        ?headerTrailing,
                        if (showCloseButton)
                          IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).closeButtonTooltip,
                            onPressed: () => Navigator.of(context).pop(),
                            icon: Icon(
                              Icons.close,
                              color: extendedColors.onBackground,
                            ),
                          ),
                      ],
                    ),
                    if (showDivider) ...<Widget>[
                      const SizedBox(height: AppSpacing.space100),
                      Divider(
                        color: dividerColor ?? colorScheme.outline,
                        height: 1,
                        thickness: 1,
                      ),
                    ],
                    SizedBox(height: bodySpacing),
                    Flexible(
                      child: MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        removeBottom: true,
                        child: body,
                      ),
                    ),
                    if (footer != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.space200),
                      footer!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@AppPreview(
  group: 'Core Overlays',
  name: 'AppBottomSheet Preview (Light)',
  size: Size(412, 340),
)
Widget previewAppBottomSheet() {
  return Align(
    alignment: Alignment.bottomCenter,
    child: AppBottomSheet(
      title: 'Summary',
      subtitle: 'Details across locations',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: const <Widget>[
          ListTile(title: Text('Option A'), trailing: Text('50')),
          ListTile(title: Text('Option B'), trailing: Text('100')),
        ],
      ),
    ),
  );
}
