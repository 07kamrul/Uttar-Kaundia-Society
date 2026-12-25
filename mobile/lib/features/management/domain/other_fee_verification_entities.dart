import '../../../core/config/app_config.dart';
import 'bulk_entities.dart';

/// `fee` = fee_payments, `picnic` = picnic_payments (their ids overlap).
enum OtherFeeKind { fee, picnic }

extension OtherFeeKindX on OtherFeeKind {
  String get apiValue => name;

  static OtherFeeKind fromApi(Object? v) => v == 'picnic' ? OtherFeeKind.picnic : OtherFeeKind.fee;
}

/// One row of GET /admin/other-fee-payments (pay_verify_other_fees).
class AdminOtherFeePayment {
  const AdminOtherFeePayment({
    required this.id,
    required this.kind,
    required this.memberName,
    required this.memberDisplayId,
    required this.feeLabel,
    required this.amount,
    required this.method,
    required this.receiptNo,
    required this.paymentDate,
    required this.proofUrl,
    required this.status,
    required this.rejectionReason,
    this.accountSnapshot,
    this.createdAt,
  });

  factory AdminOtherFeePayment.fromJson(Map<dynamic, dynamic> j) {
    final amount = j['amount'];
    final proof = j['proof_url']?.toString();
    return AdminOtherFeePayment(
      id: (j['id'] as num).toInt(),
      kind: OtherFeeKindX.fromApi(j['kind']),
      memberName: j['member_name']?.toString(),
      memberDisplayId: j['member_display_id']?.toString(),
      feeLabel: j['fee_label']?.toString() ?? '',
      amount: amount is num ? amount : num.tryParse('$amount') ?? 0,
      method: j['payment_method']?.toString(),
      receiptNo: j['receipt_no']?.toString(),
      paymentDate: j['payment_date']?.toString() ?? '',
      proofUrl: proof == null || proof.isEmpty ? null : AppConfig.fileUrl(proof),
      status: j['status']?.toString() ?? 'pending',
      rejectionReason: j['rejection_reason']?.toString(),
      accountSnapshot: j['payment_account_snapshot']?.toString(),
      createdAt: j['created_at']?.toString(),
    );
  }

  final int id;
  final OtherFeeKind kind;
  final String? memberName;
  final String? memberDisplayId;
  final String feeLabel;
  final num amount;
  final String? method;
  final String? receiptNo;
  final String paymentDate;
  final String? proofUrl;
  final String status;
  final String? rejectionReason;

  /// Masked society account paid into. The list endpoint computes it but does
  /// not send it yet; it shows here as soon as it does.
  final String? accountSnapshot;

  /// When the member sent the payment in (ISO timestamp).
  final String? createdAt;

  /// Unique per row: `picnic:4`.
  String get key => '${kind.apiValue}:$id';

  bool get isPending => status == 'pending';
}

/// [exactTotal] of other-fee payments.
String otherFeeTotalString(Iterable<AdminOtherFeePayment> rows) => exactTotal(rows.map((r) => r.amount));
