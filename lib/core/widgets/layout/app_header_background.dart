import 'package:flutter/services.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/theme/app_extended_colors.dart';
import 'package:flutter_blueprint/core/theme/app_theme.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Header gradient families for edge-to-edge page backdrops.
enum AppHeaderStyle {
  /// Mint-sky fade transitioning seamlessly into `extendedColors.background`.
  mintSky,

  /// Sky-blue fade transitioning seamlessly into `extendedColors.background`.
  skyBlue,

  /// Deep brand gradient with rounded bottom corners for hero/root headers.
  brand,
}

/// Height presets below the device's top safe-area inset (`MediaQuery.paddingOf`).
enum AppHeaderSize { compact, medium, tall }

/// Reusable edge-to-edge top header gradient backdrop supporting 3 gradient
/// families ([AppHeaderStyle]) and adaptive height presets ([AppHeaderSize]).
///
/// Wraps a page (typically a [Scaffold] with `backgroundColor: Colors.transparent`)
/// so the gradient extends naturally behind the system status bar without black
/// system-bar gaps while updating [SystemUiOverlayStyle] icon brightness.
class AppHeaderBackground extends StatelessWidget {
  const AppHeaderBackground({
    required this.child,
    this.style = AppHeaderStyle.mintSky,
    this.size = AppHeaderSize.compact,
    this.contentHeight,
    this.bottomRadius,
    super.key,
  });

  final Widget child;
  final AppHeaderStyle style;
  final AppHeaderSize size;

  /// Optional explicit height below the top safe-area inset.
  final double? contentHeight;

  /// Optional bottom corner radius; defaults to `24` for [AppHeaderStyle.brand]
  /// and `0` for fade styles.
  final double? bottomRadius;

  static const double _brandDefaultRadius = 24;

  double _resolveContentHeight() {
    if (contentHeight != null) {
      return contentHeight!;
    }

    return switch ((style, size)) {
      (AppHeaderStyle.mintSky, AppHeaderSize.compact) => 64,
      (AppHeaderStyle.mintSky, AppHeaderSize.medium) => 130,
      (AppHeaderStyle.mintSky, AppHeaderSize.tall) => 189,
      (AppHeaderStyle.skyBlue, AppHeaderSize.compact) => 54,
      (AppHeaderStyle.skyBlue, AppHeaderSize.medium) => 86,
      (AppHeaderStyle.skyBlue, AppHeaderSize.tall) => 189,
      (AppHeaderStyle.brand, AppHeaderSize.compact) => 89,
      (AppHeaderStyle.brand, AppHeaderSize.medium) => 130,
      (AppHeaderStyle.brand, AppHeaderSize.tall) => 189,
    };
  }

  LinearGradient _resolveGradient(AppExtendedColors colors) {
    return switch (style) {
      AppHeaderStyle.mintSky => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const <double>[0.39, 0.60, 0.80, 1.0],
        colors: <Color>[
          colors.headerMintTop,
          colors.headerMintMid,
          colors.headerMintBottom,
          colors.background,
        ],
      ),
      AppHeaderStyle.skyBlue => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const <double>[0.39, 0.60, 0.80, 1.0],
        colors: <Color>[
          colors.headerSkyTop,
          colors.headerSkyTop,
          colors.headerSkyBottom,
          colors.background,
        ],
      ),
      AppHeaderStyle.brand => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const <double>[0.10, 0.47, 0.76, 1.0],
        colors: <Color>[
          colors.gradientPrimary,
          colors.gradientSecondary,
          colors.gradientTertiary,
          colors.gradientQuaternary,
        ],
      ),
    };
  }

  SystemUiOverlayStyle _resolveOverlayStyle(BuildContext context) {
    if (style == AppHeaderStyle.brand) {
      return AppTheme.systemOverlayStyleFor(Brightness.dark);
    }
    return AppTheme.systemOverlayStyleFor(context.colorScheme.brightness);
  }

  @override
  Widget build(BuildContext context) {
    final extendedColors = context.extendedColors;
    final topInset = MediaQuery.paddingOf(context).top;
    final totalHeight = topInset + _resolveContentHeight();
    final effectiveBottomRadius =
        bottomRadius ??
        (style == AppHeaderStyle.brand ? _brandDefaultRadius : 0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _resolveOverlayStyle(context),
      child: ColoredBox(
        color: extendedColors.background,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: totalHeight,
              child: ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: _resolveGradient(extendedColors),
                    borderRadius: effectiveBottomRadius > 0
                        ? BorderRadius.vertical(
                            bottom: Radius.circular(effectiveBottomRadius),
                          )
                        : null,
                  ),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

@AppPreview(
  group: 'Core Widgets',
  name: 'Header Background - MintSky Compact',
  size: Size(412, 220),
)
Widget previewAppHeaderMintSkyCompact() {
  return AppHeaderBackground(
    style: AppHeaderStyle.mintSky,
    size: AppHeaderSize.compact,
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Dashboard')),
      body: const SizedBox.shrink(),
    ),
  );
}

@AppPreview(
  group: 'Core Widgets',
  name: 'Header Background - Brand',
  size: Size(412, 240),
)
Widget previewAppHeaderBrand() {
  return const AppHeaderBackground(
    style: AppHeaderStyle.brand,
    size: AppHeaderSize.compact,
    child: SizedBox.expand(),
  );
}
