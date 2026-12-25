import '../../../core/enums/enums.dart';
import '../domain/bulk_entities.dart';
import '../domain/cost_share_verification_entities.dart';
import '../domain/verification_row.dart';
import 'admin_repository.dart';
import 'cost_share_payment_repository.dart';
import 'other_fee_verification_repository.dart';

/// The three committee queues behind one page: every call goes to the table
/// the row belongs to.
class VerificationsRepository {
  VerificationsRepository({
    required InstallmentPaymentRepository installments,
    required CostSharePaymentRepository costShares,
    OtherFeeVerificationRepository? otherFees,
  })  : _installments = installments,
        _costShares = costShares,
        _otherFeesOrNull = otherFees;

  final InstallmentPaymentRepository _installments;
  final CostSharePaymentRepository _costShares;

  /// Null while other-fee verification is switched off; the page then has no
  /// such tab, so nothing asks for it.
  final OtherFeeVerificationRepository? _otherFeesOrNull;

  OtherFeeVerificationRepository get _otherFees =>
      _otherFeesOrNull ?? (throw StateError('Other-fee verification is switched off'));

  Future<List<VerificationRow>> list(VerificationKind kind, SubmissionStatus status) async => switch (kind) {
        VerificationKind.installment =>
          (await _installments.listForAdmin(status: status.apiName)).map(VerificationRow.fromInstallment).toList(),
        VerificationKind.costShare =>
          (await _costShares.list(status: status.apiName)).map(VerificationRow.fromCostShare).toList(),
        VerificationKind.otherFee =>
          (await _otherFees.list(status: status.apiName)).map(VerificationRow.fromOtherFee).toList(),
      };

  Future<PendingVerificationCounts> counts() => _costShares.pendingCounts();

  Future<void> approve(VerificationRow row) async {
    if (row.feeKind case final table?) return _otherFees.approve(table, row.id);
    await (row.kind == VerificationKind.installment ? _installments.approve(row.id) : _costShares.approve(row.id));
  }

  Future<void> reject(VerificationRow row, String reason) async {
    if (row.feeKind case final table?) return _otherFees.reject(table, row.id, reason);
    await (row.kind == VerificationKind.installment
        ? _installments.reject(row.id, reason)
        : _costShares.reject(row.id, reason));
  }

  /// One request for all [rows], with their count and exact total as the
  /// server's check that nothing changed meanwhile.
  Future<BulkApproveResult> bulkApprove(List<VerificationRow> rows) {
    final total = exactTotal(rows.map((r) => r.amount));
    if (rows.every((r) => r.kind == VerificationKind.installment)) {
      return _installments
          .bulkApprove([for (final r in rows) r.id], expectedCount: rows.length, expectedTotal: total);
    }
    return _costShares
        .bulkApprove([for (final r in rows) r.bulkItem], expectedCount: rows.length, expectedTotal: total);
  }
}
