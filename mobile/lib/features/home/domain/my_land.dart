import '../../member/domain/member_entities.dart';

/// Status shown on a property card.
enum PropertyCardStatus { approved, pending, needsDag }

/// Derived only from data the API already returns (Angular `propertyStatus`).
PropertyCardStatus propertyStatus(MemberProperty property, List<MemberPropertyRequest> requests) {
  final isWaiting = requests.any((r) => r.status == PropertyRequestStatus.pending && r.propertyId == property.id);
  if (isWaiting) return PropertyCardStatus.pending;
  final hasDag = (property.dagNoCs ?? '').isNotEmpty || (property.dagNoRs ?? '').isNotEmpty;
  return hasDag ? PropertyCardStatus.approved : PropertyCardStatus.needsDag;
}

/// The member's own properties plus the requests that refine their status.
class MyLandData {
  const MyLandData({required this.properties, required this.requests});

  final List<MemberProperty> properties;
  final List<MemberPropertyRequest> requests;
}
