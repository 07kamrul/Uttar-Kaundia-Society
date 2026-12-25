import '../domain/finance_entities.dart';

String? _orNull(String? text) {
  final trimmed = text?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

Map<String, dynamic> _common(FinanceTransactionInput input) => {
      'txn_date': input.txnDate,
      'type': input.type.apiName,
      'category_id': input.categoryId,
      'amount': input.amount,
      'description': input.description,
      'reference_no': _orNull(input.referenceNo),
      'internal_notes': _orNull(input.internalNotes),
      if (input.status case final status?) 'status': status.apiName,
    };

/// A link of a kind this app does not know is not sent, so it stays as it is.
Map<String, dynamic> _income(FinanceTransactionInput input) => {
      if (input.linkedPaymentType != PaymentSourceType.unknown) ...{
        'linked_payment_type': input.linkedPaymentType?.apiName,
        'linked_payment_id': input.linkedPaymentId,
      },
      'income_source': _orNull(input.incomeSource),
      'income_justification': _orNull(input.incomeJustification),
      'is_foreign_funding': input.isForeignFunding,
      'government_approval_ref': _orNull(input.governmentApprovalRef),
    };

const _noIncome = <String, dynamic>{
  'linked_payment_type': null,
  'linked_payment_id': null,
  'income_source': null,
  'income_justification': null,
  'is_foreign_funding': false,
  'government_approval_ref': null,
};

/// Links and income sources belong to incomes only; the server refuses them on
/// a new expense.
Map<String, dynamic> financeCreateBody(FinanceTransactionInput input) =>
    {..._common(input), if (input.type != FinanceType.expense) ..._income(input)};

/// The server keeps whatever an update leaves out, so an expense says plainly
/// that it has no link and no income source.
Map<String, dynamic> financeUpdateBody(FinanceTransactionInput input) =>
    {..._common(input), ...(input.type == FinanceType.expense ? _noIncome : _income(input))};
