import 'package:dio/dio.dart' show MultipartFile;

import '../../../governance/presentation/list_form_cubit.dart';
import '../../data/payment_accounts_repository.dart';
import '../../domain/payment_account_admin_entities.dart';

enum PaymentAccountSaveResult { failed, saved, savedWithoutQr }

/// Every account plus the chosen filters. Filtering happens here, so ordering
/// and the "last active account" warning always see the complete list.
class PaymentAccountsData {
  const PaymentAccountsData({required this.accounts, this.type, this.active});

  final List<AdminPaymentAccount> accounts;

  /// Null shows both types.
  final PaymentAccountType? type;

  /// Null shows active and inactive accounts.
  final bool? active;

  List<AdminPaymentAccount> get visible => [
        for (final a in accounts)
          if ((type == null || a.type == type) && (active == null || a.isActive == active)) a,
      ];

  bool isLastActiveOfType(AdminPaymentAccount account) =>
      account.isActive && accounts.where((a) => a.type == account.type && a.isActive).length <= 1;

  bool canMove(AdminPaymentAccount account, int delta) => _neighbour(account, delta) != null;

  /// The visible account [account] would change places with. Accounts are
  /// listed type by type, so a move never leaves the type.
  AdminPaymentAccount? _neighbour(AdminPaymentAccount account, int delta) {
    final shown = visible;
    final index = shown.indexWhere((a) => a.id == account.id);
    final target = index + delta;
    if (index < 0 || target < 0 || target >= shown.length) return null;
    return shown[target].type == account.type ? shown[target] : null;
  }

  /// The complete id list after the move; null when it is not possible.
  List<int>? idsAfterMove(AdminPaymentAccount account, int delta) {
    final neighbour = _neighbour(account, delta);
    if (neighbour == null) return null;
    final rest = [for (final a in accounts) if (a.id != account.id) a.id];
    final at = rest.indexOf(neighbour.id) + (delta > 0 ? 1 : 0);
    return [...rest.take(at), account.id, ...rest.skip(at)];
  }
}

class PaymentAccountsCubit extends ListFormCubit<PaymentAccountsData> {
  PaymentAccountsCubit(this._repository);

  final PaymentAccountsRepository _repository;

  @override
  Future<PaymentAccountsData> fetch() async {
    final accounts = await _repository.list();
    return PaymentAccountsData(accounts: accounts, type: state.data?.type, active: state.data?.active);
  }

  void setType(PaymentAccountType? type) => _filter((d) => (type, d.active));

  void setActive(bool? active) => _filter((d) => (d.type, active));

  void _filter((PaymentAccountType?, bool?) Function(PaymentAccountsData data) change) {
    final data = state.data;
    if (data == null) return;
    final (type, active) = change(data);
    emit(state.copyWith(data: PaymentAccountsData(accounts: data.accounts, type: type, active: active)));
  }

  void clearActionError() => emit(state.copyWith(clearActionError: true));

  Future<bool> move(AdminPaymentAccount account, int delta) async {
    final ids = state.data?.idsAfterMove(account, delta);
    if (ids == null) return false;
    return run(() => _repository.reorder(ids));
  }

  Future<bool> toggle(AdminPaymentAccount account) =>
      run(() => _repository.setActive(account.id, active: !account.isActive));

  /// [qrImage] builds the upload for each attempt. The picture goes first: when
  /// it fails nothing was saved yet, so trying again cannot create the account
  /// a second time.
  Future<PaymentAccountSaveResult> save(
    PaymentAccountInput input, {
    AdminPaymentAccount? editing,
    MultipartFile Function()? qrImage,
  }) async {
    if (input.problems.isNotEmpty) return PaymentAccountSaveResult.failed;
    var qrKept = true;
    final done = await run(() async {
      final path = qrImage == null ? null : await _repository.uploadQr(qrImage());
      final saved = await _send(input, editing, path);
      qrKept = path == null || saved.qrImagePath == path;
    });
    if (!done) return PaymentAccountSaveResult.failed;
    return qrKept ? PaymentAccountSaveResult.saved : PaymentAccountSaveResult.savedWithoutQr;
  }

  Future<AdminPaymentAccount> _send(PaymentAccountInput input, AdminPaymentAccount? editing, String? qrPath) =>
      editing == null
          ? _repository.create(input, qrImagePath: qrPath)
          : _repository.update(editing.id, input, qrImagePath: qrPath);
}
