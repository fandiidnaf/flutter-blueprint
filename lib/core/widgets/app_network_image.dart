import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/generated/assets.gen.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Shared cached network image widget with calm Material 3 placeholder and
/// offline/error fallback (`Assets.icons.icNoImage`).
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = AppRadius.smallBorder,
    this.backgroundColor,
    this.semanticLabel,
    this.placeholder,
    this.errorWidget,
    super.key,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final Color? backgroundColor;
  final String? semanticLabel;
  final Widget? placeholder;
  final Widget? errorWidget;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final trimmedUrl = imageUrl?.trim();
    final hasUrl = trimmedUrl != null && trimmedUrl.isNotEmpty;
    final containerColor = backgroundColor ?? colorScheme.surfaceContainerLow;
    final fadeDuration = AppMotion.resolveDuration(context, AppMotion.fast);

    final resolvedPlaceholder =
        placeholder ?? _LoadingPlaceholder(color: containerColor);
    final resolvedError =
        errorWidget ?? _EmptyImageFallback(color: containerColor);

    final Widget imageContent = hasUrl
        ? CachedNetworkImage(
            imageUrl: trimmedUrl,
            width: width,
            height: height,
            fit: fit,
            fadeInDuration: fadeDuration,
            fadeOutDuration: fadeDuration,
            placeholder: (_, _) => resolvedPlaceholder,
            errorWidget: (_, _, _) => resolvedError,
          )
        : resolvedError;

    final clipped = ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(width: width, height: height, child: imageContent),
    );

    if (semanticLabel == null || semanticLabel!.isEmpty) {
      return ExcludeSemantics(child: clipped);
    }

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(child: clipped),
    );
  }
}

class _LoadingPlaceholder extends StatelessWidget {
  const _LoadingPlaceholder({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: color);
  }
}

class _EmptyImageFallback extends StatelessWidget {
  const _EmptyImageFallback({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space100),
          child: Assets.icons.icNoImage.svg(
            width: AppSpacing.space300,
            height: AppSpacing.space300,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
