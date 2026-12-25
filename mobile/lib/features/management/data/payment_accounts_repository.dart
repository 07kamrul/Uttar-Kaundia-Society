import 'package:dio/dio.dart' show FormData, MultipartFile;

import '../../../core/network/api_client.dart';
import '../../../core/validation/bd_input.dart';
import '../domain/payment_account_admin_entities.dart';

/// Society payment accounts (backend routes/payment_accounts.py, permission
/// manage_payment_accounts).
class PaymentAccountsRepository {
  PaymentAccountsRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;
  static const _base = '/admin/payment-accounts';

  /// Every account, ordered by type, then display order.
  Future<List<AdminPaymentAccount>> list() async => _rows(await _api.getUri(_base));

  /// New accounts start active.
  Future<AdminPaymentAccount> create(PaymentAccountInput input, {String? qrImagePath}) async =>
      _row(await _api.post(_base, {'type': input.type.name, ..._body(input, qrImagePath)}));

  /// The type of an account never changes, so it is not sent.
  Future<AdminPaymentAccount> update(int id, PaymentAccountInput input, {String? qrImagePath}) async =>
      _row(await _api.put('$_base/$id', _body(input, qrImagePath)));

  Future<AdminPaymentAccount> setActive(int id, {required bool active}) async =>
      _row(await _api.patch('$_base/$id/status', {'status': active ? 'active' : 'inactive'}));

  /// [ids] is the complete list: the server numbers accounts by position.
  Future<List<AdminPaymentAccount>> reorder(List<int> ids) async =>
      _rows(await _api.patch('$_base/reorder', {'ids': ids}));

  /// Stores the picture and returns its server path.
  Future<String> uploadQr(MultipartFile file) async {
    final data = await _api.postMultipart('$_base/upload-qr', FormData.fromMap({'qr_image': file}));
    return data is Map ? (data['url'] ?? '').toString() : '';
  }

  /// Blank optional fields go as null: on edit that is what clears them.
  static Map<String, dynamic> _body(PaymentAccountInput i, String? qrImagePath) => {
        'label': i.label.trim(),
        if (i.isBank) ...{
          'bank_name': i.bankName.trim(),
          'branch_name': i.branchName.trim(),
          'account_name': i.accountName.trim(),
          'account_number': i.cleanAccountNumber,
          'routing_number': i.cleanRoutingNumber,
        } else ...{
          'provider': i.provider.name,
          'mfs_number': normalizeBdMobile(i.mfsNumber) ?? i.mfsNumber.trim(),
          'account_kind': i.accountKind.name,
          'account_holder': _orNull(i.accountHolder),
        },
        'instructions': _orNull(i.instructions),
        if (qrImagePath != null) 'qr_image_url': qrImagePath,
      };

  static String? _orNull(String text) => text.trim().isEmpty ? null : text.trim();

  static AdminPaymentAccount _row(Object? raw) => AdminPaymentAccount.fromApi(raw as Map);

  static List<AdminPaymentAccount> _rows(Object? raw) => [
        if (raw is List)
          for (final row in raw)
            if (row is Map && row['id'] is num) AdminPaymentAccount.fromApi(row),
      ];
}
