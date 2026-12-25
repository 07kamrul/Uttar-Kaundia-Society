import 'dart:math' show Point;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/format/bn_format.dart';

/// A corner of a shape being drawn: drag to move, long press to remove.
/// Shared by the member editor and the committee's drawing page.
Marker vertexMarker(
  BuildContext context, {
  required MapController controller,
  required int index,
  required LatLng point,
  required ValueChanged<LatLng> onMoved,
  required VoidCallback onRemove,
  VoidCallback? onMoveStart,
  VoidCallback? onMoveEnd,
}) {
  return Marker(
    point: point,
    width: kMinInteractiveDimension,
    height: kMinInteractiveDimension,
    alignment: Alignment.center,
    child: GestureDetector(
      onPanStart: onMoveStart == null ? null : (_) => onMoveStart(),
      onPanEnd: onMoveEnd == null ? null : (_) => onMoveEnd(),
      onPanCancel: onMoveEnd,
      onPanUpdate: (details) {
        // Convert the pixel delta to a geographic offset around the vertex.
        final camera = controller.camera;
        onMoved(camera.pointToLatLng(
          camera.project(point) + Point<double>(details.delta.dx, details.delta.dy),
        ));
      },
      onLongPress: onRemove,
      // No Tooltip: it would take the long press.
      child: Semantics(
        label: bnNumber(index + 1, locale: Localizations.localeOf(context).languageCode),
        child: Icon(
          Icons.location_on,
          color: Theme.of(context).colorScheme.primary,
          size: 32,
        ),
      ),
    ),
  );
}
