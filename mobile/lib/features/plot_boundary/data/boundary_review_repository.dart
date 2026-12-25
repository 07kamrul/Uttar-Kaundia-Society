import 'package:latlong2/latlong.dart';

import '../../../core/network/api_client.dart';
import '../domain/boundary_review_entities.dart';
import '../domain/geo.dart';
import '../domain/land_entities.dart';
import '../domain/land_mappers.dart';
import '../domain/plot_boundary_mappers.dart';
import 'boundary_review_mappers.dart';
import 'land_data_dtos.dart';

/// The committee's side of plot boundaries. Decisions need `boundary.review`;
/// drawing, deleting, evidence and disputes need `boundary.manage`.
class BoundaryReviewRepository {
  BoundaryReviewRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  static const _boundaries = '/admin/plot-boundaries';
  static const _versions = '/admin/plot-boundary-versions';
  static const _disputes = '/admin/boundary-disputes';

  Future<List<AdminBoundary>> list(BoundaryQueueStatus status) async {
    final data = await _api.getUri(_boundaries, query: {
      'status': status.name,
      // Without this the server leaves deleted ones out, whatever the status.
      if (status == BoundaryQueueStatus.deleted) 'include_deleted': 'true',
    });
    return _rows(data, adminBoundaryFromJson);
  }

  Future<int> pendingCount() async {
    final data = await _api.getUri('$_boundaries/pending/count');
    final count = data is Map ? data['count'] : null;
    return count is num ? count.toInt() : 0;
  }

  /// RS plots around a shape, for comparison only.
  Future<List<List<LatLng>>> rsPlots(SocietyBbox bbox) async {
    final data = await _api.getUri('/admin/rs-dag-layer', query: {'bbox': bbox.queryValue});
    final collection =
        data is Map ? LandCollectionDto.fromJson(data).toEntity() : const LandCollection();
    return [for (final plot in collection.plots) ...plot.rings];
  }

  Future<AdminBoundary> approve(int versionId, {String? note}) async =>
      _boundary(await _api.post('$_versions/$versionId/approve', {'note': note}));

  Future<AdminBoundary> reject(int versionId, String note) async =>
      _boundary(await _api.post('$_versions/$versionId/reject', {'note': note}));

  /// Adds a boundary for a member; it is live at once.
  Future<AdminBoundary> create({
    required int memberId,
    required int propertyId,
    required List<LatLng> points,
    required bool confirmOverlap,
  }) async =>
      _boundary(await _api.post(_boundaries, {
        'member_id': memberId,
        'property_id': propertyId,
        'geometry': polygonBody(points),
        'confirm_overlap': confirmOverlap,
      }));

  /// Corrects a boundary; it is live at once. The server insists on the
  /// property even though it cannot change here.
  Future<AdminBoundary> edit({
    required int id,
    required int propertyId,
    required List<LatLng> points,
    required bool confirmOverlap,
  }) async =>
      _boundary(await _api.put('$_boundaries/$id', {
        'property_id': propertyId,
        'geometry': polygonBody(points),
        'confirm_overlap': confirmOverlap,
      }));

  Future<AdminBoundary> delete(int id, String reason) async =>
      _boundary(await _api.delete('$_boundaries/$id', {'reason': reason}));

  Future<List<AdminBoundaryVersion>> versions(int id) async =>
      _rows(await _api.getUri('$_boundaries/$id/versions'), adminVersionFromJson);

  /// Everything known about a boundary as GeoJSON; the export is logged.
  Future<Object?> evidence(int id) async => await _api.getUri('$_boundaries/$id/evidence') as Object?;

  Future<List<BoundaryDispute>> disputes(DisputeStatus status) async =>
      _rows(await _api.getUri(_disputes, query: {'status': status.name}), boundaryDisputeFromJson);

  Future<void> resolveDispute(int id, String note, {required bool dismiss}) =>
      _api.post('$_disputes/$id/resolve', {'resolution_note': note, 'dismiss': dismiss});

  static AdminBoundary _boundary(dynamic data) {
    if (data is! Map) throw const FormatException('Unexpected boundary payload');
    return adminBoundaryFromJson(data);
  }

  static List<T> _rows<T>(dynamic data, T Function(Map<dynamic, dynamic>) map) {
    if (data is! List) throw const FormatException('Unexpected list payload');
    return [
      for (final row in data)
        if (row is Map) map(row),
    ];
  }
}
