import '../../../core/network/api_client.dart';
import '../domain/bulk_entities.dart';
import '../domain/cost_share_verification_entities.dart';

/// Committee side of member cost-share payments plus the combined pending
/// count and bulk approve (Angular CostSharePaymentService).
class CostSharePaymentRepository {
  CostSharePaymentRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;
  static const _base = '/admin/cost-share-payments';

  Future<List<AdminCostSharePayment>> list({String? status}) async {
    final data = await _api.getUri(_base, query: {if (status != null) 'status': status});
    return [for (final r in (data as List).whereType<Map>()) AdminCostSharePayment.fromJson(r)];
  }

  Future<AdminCostSharePayment> approve(int id) async {
    final data = await _api.post('$_base/$id/approve', <String, dynamic>{});
    return AdminCostSharePayment.fromJson(data as Map);
  }

  Future<AdminCostSharePayment> reject(int id, String reason) async {
    final data = await _api.post('$_base/$id/reject', {'reason': reason});
    return AdminCostSharePayment.fromJson(data as Map);
  }

  Future<PendingVerificationCounts> pendingCounts() async {
    final data = await _api.getUri('/admin/payment-verifications/pending-count');
    return PendingVerificationCounts.fromJson(data as Map);
  }

  /// Approves [items] of any kind in one request. [expectedCount] and
  /// [expectedTotal] are the stale guard: the server answers 409 and writes
  /// nothing when they no longer match. Results come back per item.
  Future<BulkApproveResult> bulkApprove(
    List<Map<String, Object>> items, {
    required int expectedCount,
    required String expectedTotal,
  }) async {
    final data = await _api.post('/admin/payment-verifications/bulk-approve', {
      'items': items,
      'expected_count': expectedCount,
      'expected_total': expectedTotal,
    });
    return BulkApproveResult.fromJson(data as Map);
  }
}
