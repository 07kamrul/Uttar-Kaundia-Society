import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/data_saver/data_saver.dart';
import '../../domain/geo.dart';
import 'map/map_tile_gate.dart';
import 'map/plot_map_canvas.dart' show kMapMaxZoom, kMapMinZoom;

/// Same colours as the web review map.
const reviewShapeColor = Color(0xFFC9861E);
const _referenceColor = Color(0xFFB5530A);

/// Closest zoom used when a shape is first shown.
const double _shapeZoom = 18;
const double _drawZoom = 17;

/// Base map of the review pages, opened on [focus]. With data saver on, map
/// pictures are fetched only when asked for.
class ReviewMap extends StatefulWidget {
  const ReviewMap({
    super.key,
    required this.layers,
    this.focus = const [],
    this.controller,
    this.onTap,
    this.tileProvider,
  });

  final List<Widget> layers;
  final List<LatLng> focus;
  final MapController? controller;

  /// Null makes the map a picture: the page scrolls over it.
  final ValueChanged<LatLng>? onTap;

  /// Overrides the network tile provider (tests).
  final TileProvider? tileProvider;

  @override
  State<ReviewMap> createState() => _ReviewMapState();
}

class _ReviewMapState extends State<ReviewMap> {
  late bool _showTiles = !dataSaverActive();

  @override
  Widget build(BuildContext context) {
    final box = SocietyBbox.around(widget.focus);
    final onTap = widget.onTap;
    final map = FlutterMap(
      mapController: widget.controller,
      options: MapOptions(
        initialCenter: const LatLng(AppConfig.societyCenterLat, AppConfig.societyCenterLng),
        initialZoom: _drawZoom,
        initialCameraFit: box == null
            ? null
            : CameraFit.bounds(
                bounds: LatLngBounds(LatLng(box.minLat, box.minLng), LatLng(box.maxLat, box.maxLng)),
                padding: const EdgeInsets.all(48),
                maxZoom: _shapeZoom,
              ),
        minZoom: kMapMinZoom,
        maxZoom: kMapMaxZoom,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        interactionOptions: InteractionOptions(
          flags: onTap == null ? InteractiveFlag.none : InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onTap: onTap == null ? null : (_, point) => onTap(point),
      ),
      children: [
        if (_showTiles)
          TileLayer(
            urlTemplate: AppConfig.mapTileUrl,
            maxZoom: kMapMaxZoom,
            tileProvider: widget.tileProvider,
            userAgentPackageName: 'bd.kaundia.app',
          ),
        ...widget.layers,
        if (_showTiles) const _Attribution(),
      ],
    );
    return Stack(
      children: [
        Positioned.fill(child: onTap == null ? IgnorePointer(child: map) : map),
        if (!_showTiles)
          Positioned.fill(child: MapTileGateCard(onShow: () => setState(() => _showTiles = true))),
      ],
    );
  }
}

class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.bottomEnd,
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.75),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Text('© OpenStreetMap contributors', style: Theme.of(context).textTheme.labelSmall),
          ),
        ),
      );
}

/// The reviewed shape on top of the dashed RS plots around it.
List<Widget> reviewShapeLayers(List<LatLng> shape, {List<List<LatLng>> reference = const []}) => [
      if (reference.isNotEmpty)
        PolygonLayer(polygons: [
          for (final ring in reference)
            Polygon(
              points: ring,
              color: _referenceColor.withValues(alpha: 0.06),
              borderColor: _referenceColor,
              borderStrokeWidth: 1.2,
              pattern: StrokePattern.dashed(segments: const [5, 4]),
            ),
        ]),
      if (shape.length >= 3)
        PolygonLayer(polygons: [
          Polygon(
            points: shape,
            color: reviewShapeColor.withValues(alpha: 0.3),
            borderColor: reviewShapeColor,
            borderStrokeWidth: 2,
          ),
        ]),
    ];
