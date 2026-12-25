import '../../../core/network/api_client.dart';
import '../domain/fee_payment_entities.dart';

/// Every recorded fee payment (backend routes/fee_payments.py, permission
/// member.view_all).
class FeePaymentsRepository {
  FeePaymentsRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  Future<FeePaymentsLedger> list(FeePaymentsFilter filter) async => FeePaymentsLedger.fromApi(
        await _api.getUri('/admin/fee-payments', query: {
          if (filter.feeType.isNotEmpty) 'fee_type': filter.feeType,
          if (filter.memberId != null) 'member_id': filter.memberId,
          if (filter.dateFrom.isNotEmpty) 'date_from': filter.dateFrom,
          if (filter.dateTo.isNotEmpty) 'date_to': filter.dateTo,
        }),
      );
}
