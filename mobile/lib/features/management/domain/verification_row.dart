import 'package:equatable/equatable.dart';

import '../../../core/enums/enums.dart';
import '../../registers/data/registers_json.dart';
import 'bulk_entities.dart';
import 'cost_share_verification_entities.dart';
import 'finance_entities.dart';
import 'other_fee_verification_entities.dart';
import 'payment_method_code.dart';

/// The three queues of member payments waiting for the committee.
enum VerificationKind {
  installment('installment'),
  costShare('cost_share'),
  otherFee('other_fee');

  const VerificationKind(this.apiValue);

  final String apiValue;
}

/// Method chips above the queue, in the order the web lists them.
enum VerificationMethod { bkash, nagad, rocket, bank, cash }

extension PendingCountOf on PendingVerificationCounts {
  int of(VerificationKind kind) => switch (kind) {
        VerificationKind.installment => installment,
        VerificationKind.costShare => costShare,
        VerificationKind.otherFee => otherFee,
      };
}

/// One thing the member is paying for: a month, a cost share or a fee.
class VerificationItem extends Equatable {
  const VerificationItem({this.label, this.year, this.month, required this.amount});

  /// Null for a month (see [year] and [month]) and when the server has no title.
  final String? label;
  final int? year;
  final int? month;
  final num amount;

  @override
  List<Object?> get props => [label, year, month, amount];
}

/// One queue entry, whichever table it came from (Angular verification-row).
class VerificationRow extends Equatable {
  const VerificationRow({
    required this.kind,
    required this.id,
    this.feeKind,
    required this.memberName,
    required this.memberDisplayId,
    required this.items,
    required this.amount,
    this.remaining,
    required this.method,
    required this.transactionRef,
    this.accountSnapshot,
    required this.paidOn,
    required this.submittedAt,
    this.senderAccount,
    this.note,
    required this.rejectionReason,
    required this.proofUrl,
    required this.status,
  });

  factory VerificationRow.fromInstallment(AdminInstallmentPayment p) => VerificationRow(
        kind: VerificationKind.installment,
        id: p.id,
        memberName: blankToNull(p.memberName),
        memberDisplayId: blankToNull(p.memberDisplayId),
        items: [for (final i in p.installments) VerificationItem(year: i.year, month: i.month, amount: i.amount)],
        amount: p.amount,
        method: p.method,
        transactionRef: p.transactionRef,
        accountSnapshot: blankToNull(p.accountSnapshot),
        paidOn: p.paidOn,
        submittedAt: blankToNull(p.createdAt),
        senderAccount: blankToNull(p.senderAccount),
        note: blankToNull(p.note),
        rejectionReason: blankToNull(p.rejectionReason),
        proofUrl: p.proofUrl,
        status: SubmissionStatusX.fromName(p.status),
      );

  factory VerificationRow.fromCostShare(AdminCostSharePayment p) => VerificationRow(
        kind: VerificationKind.costShare,
        id: p.id,
        memberName: blankToNull(p.memberName),
        memberDisplayId: blankToNull(p.memberDisplayId),
        items: [VerificationItem(label: blankToNull(p.costTitle), amount: p.amount)],
        amount: p.amount,
        remaining: p.remaining,
        method: p.method,
        transactionRef: p.transactionRef,
        paidOn: p.paidOn,
        submittedAt: blankToNull(p.createdAt),
        senderAccount: blankToNull(p.senderAccount),
        note: blankToNull(p.note),
        rejectionReason: blankToNull(p.rejectionReason),
        proofUrl: p.proofUrl,
        status: SubmissionStatusX.fromName(p.status),
      );

  factory VerificationRow.fromOtherFee(AdminOtherFeePayment p) => VerificationRow(
        kind: VerificationKind.otherFee,
        feeKind: p.kind,
        id: p.id,
        memberName: blankToNull(p.memberName),
        memberDisplayId: blankToNull(p.memberDisplayId),
        items: [VerificationItem(label: blankToNull(p.feeLabel), amount: p.amount)],
        amount: p.amount,
        method: p.method ?? '',
        transactionRef: p.receiptNo ?? '',
        accountSnapshot: blankToNull(p.accountSnapshot),
        paidOn: p.paymentDate,
        submittedAt: blankToNull(p.createdAt),
        rejectionReason: blankToNull(p.rejectionReason),
        proofUrl: p.proofUrl,
        status: SubmissionStatusX.fromName(p.status),
      );

  final VerificationKind kind;
  final int id;

  /// Other fees only: which table [id] belongs to (fee and picnic ids overlap).
  final OtherFeeKind? feeKind;
  final String? memberName;
  final String? memberDisplayId;
  final List<VerificationItem> items;
  final num amount;

  /// Cost shares only: what is still unpaid on the share.
  final num? remaining;
  final String method;
  final String transactionRef;

  /// Masked society account the member says they paid into.
  final String? accountSnapshot;

  /// yyyy-MM-dd.
  final String paidOn;

  /// When the member sent the payment in (ISO timestamp).
  final String? submittedAt;
  final String? senderAccount;
  final String? note;
  final String? rejectionReason;
  final String? proofUrl;
  final SubmissionStatus status;

  bool get isPending => status == SubmissionStatus.pending;

  /// `picnic:4`; null for the other kinds.
  String? get idRef => feeKind == null ? null : '${feeKind!.apiValue}:$id';

  /// Unique over all queues: `installment:1`, `other_fee:picnic:4`.
  String get key => verificationKey(kind.apiValue, id, idRef);

  /// This row in the body of a bulk approve.
  Map<String, Object> get bulkItem => {
        'kind': kind.apiValue,
        'id': id,
        if (idRef case final ref?) 'id_ref': ref,
      };

  /// Name, member id or TrxID, in any case.
  bool matches(String term) {
    final needle = term.trim().toLowerCase();
    return needle.isEmpty ||
        [memberName, memberDisplayId, transactionRef].any((v) => (v ?? '').toLowerCase().contains(needle));
  }

  bool isPaidBy(VerificationMethod filter) => paymentMethodCode(method) == filter.name;

  @override
  List<Object?> get props => [
        kind,
        id,
        feeKind,
        memberName,
        memberDisplayId,
        items,
        amount,
        remaining,
        method,
        transactionRef,
        accountSnapshot,
        paidOn,
        submittedAt,
        senderAccount,
        note,
        rejectionReason,
        proofUrl,
        status,
      ];
}
