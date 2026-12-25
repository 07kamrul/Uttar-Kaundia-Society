import 'package:equatable/equatable.dart';

/// One active society account members pay into (backend
/// PaymentAccountPublicOut). Never built in: an account the society switches
/// off must disappear from every payment screen.
class PaymentAccount extends Equatable {
  const PaymentAccount({
    required this.id,
    required this.method,
    required this.label,
    this.number = '',
    this.accountName = '',
    this.bankName = '',
    this.branchName = '',
    this.routingNumber = '',
    this.instructions = '',
    this.qrImagePath = '',
  });

  factory PaymentAccount.fromApi(Map<dynamic, dynamic> api) {
    String text(String key) => (api[key] ?? '').toString();
    final isBank = api['type'] == 'bank';
    return PaymentAccount(
      id: (api['id'] as num).toInt(),
      method: text('method'),
      label: text('label'),
      number: text(isBank ? 'account_number' : 'mfs_number'),
      accountName: text(isBank ? 'account_name' : 'account_holder'),
      bankName: text('bank_name'),
      branchName: text('branch_name'),
      routingNumber: text('routing_number'),
      instructions: text('instructions'),
      qrImagePath: text('qr_image_url'),
    );
  }

  /// Rows without an id are skipped: the server refuses payments to them.
  static List<PaymentAccount> listFromApi(Object? raw) => [
        if (raw is List)
          for (final row in raw)
            if (row is Map && row['id'] is num) PaymentAccount.fromApi(row),
      ];

  final int id;

  /// Canonical method key: bank, bkash, nagad, rocket or other.
  final String method;
  final String label;

  /// The number a payer copies: bank account or mobile-banking number.
  final String number;
  final String accountName;
  final String bankName;
  final String branchName;
  final String routingNumber;
  final String instructions;
  final String qrImagePath;

  @override
  List<Object?> get props => [
        id, method, label, number, accountName, bankName, branchName, routingNumber, instructions, qrImagePath,
      ];
}
