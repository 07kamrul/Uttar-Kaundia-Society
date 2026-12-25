import 'package:equatable/equatable.dart';

import '../../../core/enums/enums.dart';
import '../../registers/data/registers_json.dart';

/// One recorded fee payment (GET /admin/fee-payments). The server merges picnic
/// payments in with negative ids.
class AdminFeePayment extends Equatable {
  const AdminFeePayment({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.feeType,
    required this.amount,
    required this.paymentDate,
    required this.receiptNo,
    required this.method,
    required this.note,
    required this.status,
    required this.rejectionReason,
    required this.additionalHeads,
  });

  factory AdminFeePayment.fromApi(Map<dynamic, dynamic> j) => AdminFeePayment(
        id: jsonInt(j['id']),
        memberId: jsonInt(j['member_id']),
        memberName: blankToNull(jsonStrN(j['member_name'])),
        feeType: jsonStr(j['fee_type']),
        amount: jsonNum(j['amount']),
        paymentDate: jsonStr(j['payment_date']),
        receiptNo: blankToNull(jsonStrN(j['receipt_no'])),
        method: blankToNull(jsonStrN(j['payment_method'])),
        note: blankToNull(jsonStrN(j['note'])),
        // The server's total treats a row without a status as approved.
        status: SubmissionStatusX.fromName(jsonStrN(j['status']) ?? 'approved'),
        rejectionReason: blankToNull(jsonStrN(j['rejection_reason'])),
        additionalHeads: jsonIntN(j['additional_heads']),
      );

  final int id;
  final int memberId;
  final String? memberName;
  final String feeType;
  final num amount;

  /// yyyy-MM-dd.
  final String paymentDate;
  final String? receiptNo;
  final String? method;
  final String? note;
  final SubmissionStatus status;
  final String? rejectionReason;

  /// Picnic payments only.
  final int? additionalHeads;

  @override
  List<Object?> get props => [
        id,
        memberId,
        memberName,
        feeType,
        amount,
        paymentDate,
        receiptNo,
        method,
        note,
        status,
        rejectionReason,
        additionalHeads,
      ];
}

/// The payments that match a filter. [totalCollected] counts approved rows
/// only, [count] counts every row.
class FeePaymentsLedger extends Equatable {
  const FeePaymentsLedger({required this.items, required this.totalCollected, required this.count});

  factory FeePaymentsLedger.fromApi(Object? raw) {
    final j = jsonMap(raw);
    return FeePaymentsLedger(
      items: [
        for (final row in jsonList(j['items']))
          if (row is Map) AdminFeePayment.fromApi(row),
      ],
      totalCollected: jsonNum(j['total_collected']),
      count: jsonInt(j['count']),
    );
  }

  final List<AdminFeePayment> items;
  final num totalCollected;
  final int count;

  @override
  List<Object?> get props => [items, totalCollected, count];
}

/// Filter of the ledger; empty values mean "all".
class FeePaymentsFilter extends Equatable {
  const FeePaymentsFilter({this.feeType = '', this.memberId, this.dateFrom = '', this.dateTo = ''});

  final String feeType;
  final int? memberId;

  /// yyyy-MM-dd or empty.
  final String dateFrom;
  final String dateTo;

  FeePaymentsFilter copyWith({String? feeType, String? dateFrom, String? dateTo}) => FeePaymentsFilter(
        feeType: feeType ?? this.feeType,
        memberId: memberId,
        dateFrom: dateFrom ?? this.dateFrom,
        dateTo: dateTo ?? this.dateTo,
      );

  FeePaymentsFilter withMember(int? id) =>
      FeePaymentsFilter(feeType: feeType, memberId: id, dateFrom: dateFrom, dateTo: dateTo);

  @override
  List<Object?> get props => [feeType, memberId, dateFrom, dateTo];
}
