import '../../../core/network/api_client.dart';
import '../../registers/data/registers_json.dart';
import '../domain/fee_type_draft.dart';
import '../domain/fee_type_entities.dart';

/// Fee catalogue (backend routes/fee_types.py, permission manage_fee_settings).
class FeeTypesRepository {
  FeeTypesRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;
  static const _base = '/admin/fee-types';

  Future<List<AdminFeeType>> list() async => [
        for (final row in jsonList(await _api.getUri(_base)))
          if (row is Map) AdminFeeType.fromApi(row),
      ];

  Future<void> create(FeeTypeDraft draft) => _api.post(_base, draft.toCreateBody());

  /// Sends only what differs from [fee].
  Future<void> update(AdminFeeType fee, FeeTypeDraft draft) =>
      _api.put('$_base/${fee.key}', draft.changesFrom(fee));

  Future<void> setActive(String key, {required bool active}) => _api.put('$_base/$key', {'is_active': active});

  /// Every rate the fee has had, newest first.
  Future<List<FeeRate>> versions(AdminFeeType fee) async => [
        for (final row in jsonList(await _api.getUri('$_base/${fee.key}/versions')))
          if (row is Map) FeeRate.fromApi(row, fee.calculation),
      ];

  Future<void> addVersion(String key, FeeRateInput rate) => _api.post('$_base/$key/versions', rate.toBody());

  /// The fee as the server would charge it today.
  Future<num> calculate(String key, FeeCalculationInput input) async =>
      jsonNum(jsonMap(await _api.post('$_base/$key/calculate', input.toBody()))['total']);
}
