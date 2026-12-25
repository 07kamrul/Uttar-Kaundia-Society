import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import 'dag_number.dart';

/// Where a boundary stands in the review queue; worked out by the server.
enum BoundaryQueueStatus { pending, approved, rejected, deleted }

/// Review state of one version.
enum VersionStatus { pending, approved, rejected, superseded, withdrawn }

enum DisputeStatus { open, resolved, dismissed }

/// A boundary as the committee sees it (GET /admin/plot-boundaries).
class AdminBoundary extends Equatable {
  const AdminBoundary({
    required this.id,
    required this.propertyId,
    required this.status,
    required this.memberName,
    required this.currentVersion,
    this.points = const [],
    this.pendingVersionId,
    this.isDisputed = false,
    this.memberMobile,
    this.rsDag,
    this.csDag,
    this.khatianNo,
    this.landQuantity,
    this.areaSqm,
    this.areaShotangsho,
    this.rsPlotNo,
    this.rsMatchPct,
    this.reviewNote,
    this.deletedReason,
  });

  final int id;
  final int propertyId;
  final BoundaryQueueStatus status;
  final String memberName;
  final int currentVersion;

  /// The shape awaiting review, else the live one; empty when none is drawn.
  final List<LatLng> points;

  /// The version a decision is about; null when nothing waits.
  final int? pendingVersionId;
  final bool isDisputed;
  final String? memberMobile;
  final String? rsDag;
  final String? csDag;
  final String? khatianNo;
  final String? landQuantity;
  final double? areaSqm;
  final double? areaShotangsho;

  /// RS plot the drawn shape covers best, with the share it covers.
  final String? rsPlotNo;
  final double? rsMatchPct;
  final String? reviewNote;
  final String? deletedReason;

  bool get isDeleted => status == BoundaryQueueStatus.deleted;
  bool get hasShape => points.length >= 3;

  /// `RS 120 · CS 55`; null when no dag is known.
  String? get dagSummary {
    final parts = [
      if (rsDag case final rs? when rs.isNotEmpty) 'RS $rs',
      if (csDag case final cs? when cs.isNotEmpty) 'CS $cs',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// Dag, khatian, owner or number contains [query]; Bangla digits count too.
  bool matches(String query) {
    final needle = _searchable(query);
    if (needle.isEmpty) return true;
    return [rsDag, csDag, khatianNo, memberName, '#$id']
        .whereType<String>()
        .any((value) => _searchable(value).contains(needle));
  }

  static String _searchable(String value) => toAsciiDigits(value).trim().toLowerCase();

  @override
  List<Object?> get props => [
        id,
        propertyId,
        status,
        memberName,
        currentVersion,
        points,
        pendingVersionId,
        isDisputed,
        memberMobile,
        rsDag,
        csDag,
        khatianNo,
        landQuantity,
        areaSqm,
        areaShotangsho,
        rsPlotNo,
        rsMatchPct,
        reviewNote,
        deletedReason,
      ];
}

/// One saved version of a boundary, with who made it.
class AdminBoundaryVersion extends Equatable {
  const AdminBoundaryVersion({
    required this.id,
    required this.version,
    required this.status,
    required this.changeType,
    required this.isByAdmin,
    this.actorId,
    this.note,
    this.createdAt,
  });

  final int id;
  final int version;
  final VersionStatus status;
  final String changeType;
  final bool isByAdmin;
  final int? actorId;

  /// The decision note, else the note given with the drawing.
  final String? note;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, version, status, changeType, isByAdmin, actorId, note, createdAt];
}

/// Two boundaries that overlap, or a problem reported by a member.
class BoundaryDispute extends Equatable {
  const BoundaryDispute({
    required this.id,
    required this.boundaryId,
    required this.status,
    this.otherBoundaryId,
    this.overlapSqm,
    this.note,
    this.resolutionNote,
  });

  final int id;
  final int boundaryId;
  final DisputeStatus status;
  final int? otherBoundaryId;
  final double? overlapSqm;
  final String? note;
  final String? resolutionNote;

  @override
  List<Object?> get props => [id, boundaryId, status, otherBoundaryId, overlapSqm, note, resolutionNote];
}

/// An approved boundary the shape being saved would overlap.
class BoundaryOverlap extends Equatable {
  const BoundaryOverlap({required this.boundaryId, this.areaSqm});

  final int boundaryId;
  final double? areaSqm;

  @override
  List<Object?> get props => [boundaryId, areaSqm];
}
