import '../domain/boundary_review_entities.dart';
import '../domain/plot_boundary_mappers.dart';
import 'plot_boundary_dtos.dart';

/// Hand-written JSON -> entity mappers of the committee's boundary endpoints.

AdminBoundary adminBoundaryFromJson(Map<dynamic, dynamic> json) => AdminBoundary(
      id: _int(json['id']) ?? 0,
      propertyId: _int(json['property_id']) ?? 0,
      status: _named(BoundaryQueueStatus.values, json['status'], BoundaryQueueStatus.rejected),
      memberName: _text(json['member_name']) ?? '',
      currentVersion: _int(json['current_version']) ?? 0,
      points: dtoRingToLatLng(PolygonGeometryDto.fromJson(json['geometry'])),
      pendingVersionId: _int(json['pending_version_id']),
      isDisputed: json['is_disputed'] == true,
      memberMobile: _text(json['member_mobile']),
      rsDag: _text(json['rs_dag']),
      csDag: _text(json['cs_dag']),
      khatianNo: _text(json['khatian_no']),
      landQuantity: _text(json['land_quantity']),
      areaSqm: _double(json['computed_area_sqm']),
      areaShotangsho: _double(json['computed_area_shotangsho']),
      rsPlotNo: _text(json['rs_plot_no']),
      rsMatchPct: _double(json['rs_match_pct']),
      reviewNote: _text(json['review_note']),
      deletedReason: _text(json['deleted_reason']),
    );

AdminBoundaryVersion adminVersionFromJson(Map<dynamic, dynamic> json) {
  final adminId = _int(json['changed_by_admin_id']);
  final isByAdmin = json['submitted_by_role'] == 'admin' || adminId != null;
  return AdminBoundaryVersion(
    id: _int(json['id']) ?? 0,
    version: _int(json['version']) ?? 0,
    status: _named(VersionStatus.values, json['review_status'] ?? json['status'], VersionStatus.superseded),
    changeType: _text(json['change_type']) ?? '',
    isByAdmin: isByAdmin,
    actorId: isByAdmin ? adminId : _int(json['changed_by_member_id']),
    note: _text(json['review_note']) ?? _text(json['note']),
    createdAt: DateTime.tryParse(_text(json['created_at']) ?? '')?.toLocal(),
  );
}

BoundaryDispute boundaryDisputeFromJson(Map<dynamic, dynamic> json) => BoundaryDispute(
      id: _int(json['id']) ?? 0,
      boundaryId: _int(json['boundary_id']) ?? 0,
      status: _named(DisputeStatus.values, json['status'], DisputeStatus.open),
      otherBoundaryId: _int(json['other_boundary_id']),
      overlapSqm: _double(json['overlap_area_sqm']),
      note: _text(json['note']),
      resolutionNote: _text(json['resolution_note']),
    );

/// The boundaries named in an OVERLAP_CONFIRMATION_REQUIRED answer.
List<BoundaryOverlap> overlapsFromBody(Object? body) {
  final detail = body is Map ? body['detail'] : null;
  final overlaps = detail is Map ? detail['overlaps'] : null;
  return [
    for (final o in overlaps is List ? overlaps : const [])
      if (o is Map)
        if (_int(o['boundary_id']) case final id?)
          BoundaryOverlap(boundaryId: id, areaSqm: _double(o['overlap_area_sqm'])),
  ];
}

T _named<T extends Enum>(List<T> values, Object? raw, T fallback) =>
    values.where((v) => v.name == raw).firstOrNull ?? fallback;

int? _int(Object? value) => value is num ? value.toInt() : null;

double? _double(Object? value) => value is num ? value.toDouble() : null;

String? _text(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}
