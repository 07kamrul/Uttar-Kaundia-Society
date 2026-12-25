import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Turns the [RepaintBoundary] behind a key into a PNG; injectable in tests.
typedef BoundaryCapture = Future<List<int>> Function(GlobalKey boundaryKey);

/// Renders the widget under [boundaryKey] once all its pictures are loaded.
Future<List<int>> captureBoundary(GlobalKey boundaryKey, {double scale = 1}) async {
  final context = boundaryKey.currentContext;
  if (context == null) throw StateError('The picture is not on screen');
  await _picturesReady(context);
  await WidgetsBinding.instance.endOfFrame;
  final boundary = boundaryKey.currentContext?.findRenderObject();
  if (boundary is! RenderRepaintBoundary) throw StateError('The picture was closed');
  final image = await boundary.toImage(pixelRatio: scale);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('The picture could not be encoded');
    return data.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// A picture that fails to load is not an error: the widget shows its fallback.
Future<void> _picturesReady(BuildContext context) async {
  final loading = <Future<void>>[];
  void visit(Element element) {
    final widget = element.widget;
    if (widget is Image) loading.add(precacheImage(widget.image, context, onError: (_, __) {}));
    element.visitChildren(visit);
  }

  context.visitChildElements(visit);
  await Future.wait(loading);
}
