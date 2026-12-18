import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Renders [text] with a hybrid overflow strategy while supporting intrinsic
/// dimension queries (e.g. inside `Dialog` / `IntrinsicWidth` / `IntrinsicHeight`):
/// 1. Displays normally on a single line when it fits within `maxWidth`.
/// 2. Scales down proportionally down to [minReadableScale] when a modest
///    reduction avoids wrapping or ellipsis.
/// 3. Falls back to wrapping across up to [fallbackMaxLines] lines when scaling
///    below [minReadableScale] would hurt readability.
class AppAdaptiveText extends StatelessWidget {
  /// Creates an adaptive single-or-multiline label widget.
  const AppAdaptiveText(
    this.text, {
    this.style,
    this.minReadableScale = 0.85,
    this.fallbackMaxLines = 2,
    this.fallbackSoftWrap = true,
    this.fallbackOverflow = TextOverflow.ellipsis,
    this.textAlign = TextAlign.center,
    this.scaleAlignment = Alignment.center,
    super.key,
  }) : assert(
         minReadableScale > 0 && minReadableScale <= 1,
         'minReadableScale must be in (0, 1].',
       );

  final String text;
  final TextStyle? style;
  final double minReadableScale;
  final int? fallbackMaxLines;
  final bool fallbackSoftWrap;
  final TextOverflow? fallbackOverflow;
  final TextAlign textAlign;
  final AlignmentGeometry scaleAlignment;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);

    return _AdaptiveTextBox(
      text: text,
      effectiveStyle: effectiveStyle,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      minReadableScale: minReadableScale,
      scaleAlignment: scaleAlignment,
      child: Text(
        text,
        style: style,
        maxLines: fallbackMaxLines,
        softWrap: fallbackSoftWrap,
        overflow: fallbackOverflow,
        textAlign: textAlign,
      ),
    );
  }
}

class _AdaptiveTextBox extends SingleChildRenderObjectWidget {
  const _AdaptiveTextBox({
    required this.text,
    required this.effectiveStyle,
    required this.textDirection,
    required this.textScaler,
    required this.minReadableScale,
    required this.scaleAlignment,
    required super.child,
  });

  final String text;
  final TextStyle effectiveStyle;
  final TextDirection textDirection;
  final TextScaler textScaler;
  final double minReadableScale;
  final AlignmentGeometry scaleAlignment;

  @override
  _RenderAdaptiveText createRenderObject(BuildContext context) {
    return _RenderAdaptiveText(
      text,
      effectiveStyle,
      textDirection,
      textScaler,
      minReadableScale,
      scaleAlignment,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAdaptiveText renderObject,
  ) {
    renderObject
      ..text = text
      ..effectiveStyle = effectiveStyle
      ..textDirection = textDirection
      ..textScaler = textScaler
      ..minReadableScale = minReadableScale
      ..scaleAlignment = scaleAlignment;
  }
}

class _RenderAdaptiveText extends RenderProxyBox {
  _RenderAdaptiveText(
    this._text,
    this._effectiveStyle,
    this._textDirection,
    this._textScaler,
    this._minReadableScale,
    this._scaleAlignment,
  );

  String _text;
  set text(String value) {
    if (_text == value) return;
    _text = value;
    _cachedNaturalWidth = null;
    markNeedsLayout();
  }

  TextStyle _effectiveStyle;
  set effectiveStyle(TextStyle value) {
    if (_effectiveStyle == value) return;
    _effectiveStyle = value;
    _cachedNaturalWidth = null;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    _cachedNaturalWidth = null;
    markNeedsLayout();
  }

  TextScaler _textScaler;
  set textScaler(TextScaler value) {
    if (_textScaler == value) return;
    _textScaler = value;
    _cachedNaturalWidth = null;
    markNeedsLayout();
  }

  double _minReadableScale;
  set minReadableScale(double value) {
    if (_minReadableScale == value) return;
    _minReadableScale = value;
    markNeedsLayout();
  }

  AlignmentGeometry _scaleAlignment;
  set scaleAlignment(AlignmentGeometry value) {
    if (_scaleAlignment == value) return;
    _scaleAlignment = value;
    markNeedsPaint();
  }

  double? _cachedNaturalWidth;
  double _activeScale = 1.0;
  final LayerHandle<TransformLayer> _transformLayer =
      LayerHandle<TransformLayer>();

  double get _naturalWidth {
    final cached = _cachedNaturalWidth;
    if (cached != null) return cached;
    final painter = TextPainter(
      text: TextSpan(text: _text, style: _effectiveStyle),
      maxLines: 1,
      textDirection: _textDirection,
      textScaler: _textScaler,
    )..layout();
    final width = painter.width;
    painter.dispose();
    _cachedNaturalWidth = width;
    return width;
  }

  bool _shouldScaleForWidth(double width) {
    final natural = _naturalWidth;
    return width.isFinite &&
        width > 0 &&
        natural > width &&
        natural * _minReadableScale <= width;
  }

  Matrix4 _buildTransform() {
    final child = this.child;
    if (child == null || _activeScale == 1.0) {
      return Matrix4.identity();
    }
    final resolvedAlignment = _scaleAlignment.resolve(_textDirection);
    final scaledWidth = child.size.width * _activeScale;
    final scaledHeight = child.size.height * _activeScale;
    final alignedOffset = resolvedAlignment.alongOffset(
      Offset(size.width - scaledWidth, size.height - scaledHeight),
    );
    return Matrix4.identity()
      ..translateByDouble(alignedOffset.dx, alignedOffset.dy, 0, 1)
      ..scaleByDouble(_activeScale, _activeScale, 1, 1);
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    if (_shouldScaleForWidth(width)) {
      final scale = (width / _naturalWidth).clamp(_minReadableScale, 1.0);
      return super.computeMinIntrinsicHeight(_naturalWidth + 0.5) * scale;
    }
    return super.computeMinIntrinsicHeight(width);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    if (_shouldScaleForWidth(width)) {
      final scale = (width / _naturalWidth).clamp(_minReadableScale, 1.0);
      return super.computeMaxIntrinsicHeight(_naturalWidth + 0.5) * scale;
    }
    return super.computeMaxIntrinsicHeight(width);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }

    final maxWidth = constraints.maxWidth;
    final naturalWidth = _naturalWidth;
    if (_shouldScaleForWidth(maxWidth)) {
      _activeScale = (maxWidth / naturalWidth).clamp(_minReadableScale, 1.0);
      final innerMaxWidth = math.max(naturalWidth + 0.5, maxWidth);
      child.layout(
        BoxConstraints(
          minWidth: 0,
          maxWidth: innerMaxWidth,
          minHeight: 0,
          maxHeight: constraints.maxHeight.isFinite
              ? constraints.maxHeight / _activeScale
              : double.infinity,
        ),
        parentUsesSize: true,
      );
      size = constraints.constrain(
        Size(child.size.width * _activeScale, child.size.height * _activeScale),
      );
    } else {
      _activeScale = 1.0;
      child.layout(constraints, parentUsesSize: true);
      size = child.size;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (_activeScale == 1.0) {
      _transformLayer.layer = null;
      context.paintChild(child, offset);
      return;
    }

    _transformLayer.layer = context.pushTransform(
      needsCompositing,
      offset,
      _buildTransform(),
      (innerContext, innerOffset) => innerContext.paintChild(child, innerOffset),
      oldLayer: _transformLayer.layer,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    if (_activeScale == 1.0) {
      return child.hitTest(result, position: position);
    }
    return result.addWithPaintTransform(
      transform: _buildTransform(),
      position: position,
      hitTest: (result, transformed) =>
          child.hitTest(result, position: transformed),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (_activeScale != 1.0) {
      transform.multiply(_buildTransform());
    }
  }

  @override
  void dispose() {
    _transformLayer.layer = null;
    super.dispose();
  }
}
