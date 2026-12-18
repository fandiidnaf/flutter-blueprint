import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Captures a PNG byte buffer from the [RepaintBoundary] referenced by [key].
///
/// Returns `null` if [key] is not currently mounted on a rendered
/// [RenderRepaintBoundary].
Future<Uint8List?> captureRepaintBoundaryPng(
  GlobalKey key, {
  double pixelRatio = 3,
}) async {
  final renderObject = key.currentContext?.findRenderObject();
  if (renderObject is! RenderRepaintBoundary) return null;

  final ui.Image image = renderObject.toImageSync(pixelRatio: pixelRatio);
  try {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
