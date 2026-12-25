import '../../../core/validation/bd_input.dart';
import 'finance_entities.dart';

/// How long an approved transaction can still be edited; after that only a
/// reversal corrects it. The server enforces the same limit.
const kFinanceEditWindow = Duration(days: 7);

/// What may happen to a ledger row next (Angular finance-management).
extension FinanceTransactionRulesX on FinanceTransaction {
  bool get _isOpen => status == FinanceStatus.draft || status == FinanceStatus.pending;

  /// An expense over the two-person limit that already has its first approval.
  bool get awaitsSecondApproval =>
      type == FinanceType.expense && status == FinanceStatus.pending && requiresSecondary;

  bool get canBeApproved => _isOpen && !awaitsSecondApproval;

  bool get canBeRejected => _isOpen;

  /// The server refuses to approve an expense without a receipt.
  bool get lacksReceipt => type == FinanceType.expense && attachmentUrl == null;

  bool isEditable(DateTime now) {
    if (status != FinanceStatus.approved) return true;
    final approved = _parseServerTime(approvedAt);
    return approved == null || now.difference(approved) < kFinanceEditWindow;
  }
}

/// Server times without a zone are UTC.
DateTime? _parseServerTime(String? raw) {
  final parsed = DateTime.tryParse(raw ?? '');
  if (parsed == null || parsed.isUtc) return parsed;
  return DateTime.utc(parsed.year, parsed.month, parsed.day, parsed.hour, parsed.minute, parsed.second);
}

/// The server takes at most twelve digits, two of them after the point.
final _amountPattern = RegExp(r'^\d{1,10}(\.\d{1,2})?$');

/// The typed amount, or null when it is not one the server takes. Nothing is
/// ever rounded.
num? parseFinanceAmount(String typed, {bool allowZero = false}) {
  final text = toAsciiDigits(typed).replaceAll(',', '').trim();
  if (!_amountPattern.hasMatch(text)) return null;
  final amount = num.parse(text);
  return amount > 0 || allowZero ? amount : null;
}

/// [amount] as it is put back into the amount box.
String financeAmountText(num amount) => amount % 1 == 0 ? amount.toStringAsFixed(0) : '$amount';
