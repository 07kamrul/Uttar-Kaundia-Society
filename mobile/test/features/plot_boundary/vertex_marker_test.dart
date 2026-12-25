import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/plot_boundary/presentation/widgets/vertex_marker.dart';
import 'package:latlong2/latlong.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('a corner is read out by its Bangla number', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpBn(
      tester,
      Builder(
        builder: (context) => vertexMarker(context,
            controller: MapController(), index: 1, point: const LatLng(23.8, 90.3), onMoved: (_) {}, onRemove: () {}).child,
      ),
    );
    expect(find.bySemanticsLabel('২'), findsOneWidget);
    semantics.dispose();
  });
}
