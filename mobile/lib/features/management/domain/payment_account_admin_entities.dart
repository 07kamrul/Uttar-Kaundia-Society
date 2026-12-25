import 'package:equatable/equatable.dart';

import '../../../core/validation/bd_input.dart';

/// Admin side of the society payment accounts (backend PaymentAccountOut). The
/// payer's view is `core/payments/payment_account.dart`.

enum PaymentAccountType { bank, mfs }

enum MfsProvider {
  bkash,
  nagad,
  rocket,
  upay,
  other;

  /// A provider this app does not know yet reads as "other".
  static MfsProvider? fromApi(Object? raw) =>
      raw == null ? null : values.firstWhere((p) => p.name == raw, orElse: () => other);
}

enum MfsAccountKind {
  personal,
  agent,
  merchant;

  static MfsAccountKind? fromApi(Object? raw) => values.where((k) => k.name == raw).firstOrNull;
}

class AdminPaymentAccount extends Equatable {
  const AdminPaymentAccount({
    required this.id,
    required this.type,
    required this.isActive,
    required this.displayOrder,
    required this.label,
    this.bankName = '',
    this.branchName = '',
    this.accountName = '',
    this.accountNumber = '',
    this.routingNumber = '',
    this.provider,
    this.mfsNumber = '',
    this.accountKind,
    this.accountHolder = '',
    this.instructions = '',
    this.qrImagePath = '',
  });

  factory AdminPaymentAccount.fromApi(Map<dynamic, dynamic> api) {
    String text(String key) => (api[key] ?? '').toString();
    return AdminPaymentAccount(
      id: (api['id'] as num).toInt(),
      type: api['type'] == 'bank' ? PaymentAccountType.bank : PaymentAccountType.mfs,
      isActive: api['status'] == 'active',
      displayOrder: (api['display_order'] as num?)?.toInt() ?? 0,
      label: text('label'),
      bankName: text('bank_name'),
      branchName: text('branch_name'),
      accountName: text('account_name'),
      accountNumber: text('account_number'),
      routingNumber: text('routing_number'),
      provider: MfsProvider.fromApi(api['provider']),
      mfsNumber: text('mfs_number'),
      accountKind: MfsAccountKind.fromApi(api['account_kind']),
      accountHolder: text('account_holder'),
      instructions: text('instructions'),
      qrImagePath: text('qr_image_url'),
    );
  }

  static const _visibleDigits = 4;

  final int id;
  final PaymentAccountType type;
  final bool isActive;
  final int displayOrder;
  final String label;
  final String bankName;
  final String branchName;
  final String accountName;
  final String accountNumber;
  final String routingNumber;
  final MfsProvider? provider;
  final String mfsNumber;
  final MfsAccountKind? accountKind;
  final String accountHolder;
  final String instructions;

  /// Server path of the QR picture; empty when there is none.
  final String qrImagePath;

  bool get isBank => type == PaymentAccountType.bank;

  /// `••••9012`: all but the last four digits hidden, as in payment records.
  String get maskedNumber {
    final number = isBank ? accountNumber : mfsNumber;
    if (number.length < _visibleDigits) return number;
    return '••••${number.substring(number.length - _visibleDigits)}';
  }

  @override
  List<Object?> get props => [
        id, type, isActive, displayOrder, label, bankName, branchName, accountName, accountNumber,
        routingNumber, provider, mfsNumber, accountKind, accountHolder, instructions, qrImagePath,
      ];
}

enum PaymentAccountField { label, bankName, branchName, accountName, accountNumber, routingNumber, mfsNumber }

enum PaymentAccountProblem { required, notDigits, wrongLength, invalidRouting, invalidMobile }

/// What the admin typed. [problems] applies the backend's own rules, because
/// the server answers a cleared required field on edit with a plain 500.
class PaymentAccountInput extends Equatable {
  const PaymentAccountInput({
    required this.type,
    required this.label,
    this.bankName = '',
    this.branchName = '',
    this.accountName = '',
    this.accountNumber = '',
    this.routingNumber = '',
    this.provider = MfsProvider.bkash,
    this.mfsNumber = '',
    this.accountKind = MfsAccountKind.personal,
    this.accountHolder = '',
    this.instructions = '',
  });

  static const _accountNumberMin = 6;
  static const _accountNumberMax = 24;
  static final _digits = RegExp(r'^\d+$');
  static final _routing = RegExp(r'^\d{9}$');
  static final _separators = RegExp(r'[\s\-]');

  final PaymentAccountType type;
  final String label;
  final String bankName;
  final String branchName;
  final String accountName;
  final String accountNumber;
  final String routingNumber;
  final MfsProvider provider;
  final String mfsNumber;
  final MfsAccountKind accountKind;
  final String accountHolder;
  final String instructions;

  bool get isBank => type == PaymentAccountType.bank;

  /// Latin digits without spaces or dashes.
  String get cleanAccountNumber => _clean(accountNumber);
  String get cleanRoutingNumber => _clean(routingNumber);

  static String _clean(String raw) => toAsciiDigits(raw).replaceAll(_separators, '');

  Map<PaymentAccountField, PaymentAccountProblem> get problems => {
        if (label.trim().isEmpty) PaymentAccountField.label: PaymentAccountProblem.required,
        ...isBank ? _bankProblems : _mfsProblems,
      };

  Map<PaymentAccountField, PaymentAccountProblem> get _bankProblems {
    final number = _accountNumberProblem;
    final routing = cleanRoutingNumber;
    return {
      if (bankName.trim().isEmpty) PaymentAccountField.bankName: PaymentAccountProblem.required,
      if (branchName.trim().isEmpty) PaymentAccountField.branchName: PaymentAccountProblem.required,
      if (accountName.trim().isEmpty) PaymentAccountField.accountName: PaymentAccountProblem.required,
      if (number != null) PaymentAccountField.accountNumber: number,
      if (routing.isEmpty)
        PaymentAccountField.routingNumber: PaymentAccountProblem.required
      else if (!_routing.hasMatch(routing))
        PaymentAccountField.routingNumber: PaymentAccountProblem.invalidRouting,
    };
  }

  PaymentAccountProblem? get _accountNumberProblem {
    final number = cleanAccountNumber;
    if (number.isEmpty) return PaymentAccountProblem.required;
    if (!_digits.hasMatch(number)) return PaymentAccountProblem.notDigits;
    final fits = number.length >= _accountNumberMin && number.length <= _accountNumberMax;
    return fits ? null : PaymentAccountProblem.wrongLength;
  }

  Map<PaymentAccountField, PaymentAccountProblem> get _mfsProblems => {
        if (mfsNumber.trim().isEmpty)
          PaymentAccountField.mfsNumber: PaymentAccountProblem.required
        else if (normalizeBdMobile(mfsNumber) == null)
          PaymentAccountField.mfsNumber: PaymentAccountProblem.invalidMobile,
      };

  PaymentAccountInput copyWith({
    String? label,
    String? branchName,
    String? accountNumber,
    String? routingNumber,
    String? mfsNumber,
  }) =>
      PaymentAccountInput(
        type: type,
        label: label ?? this.label,
        bankName: bankName,
        branchName: branchName ?? this.branchName,
        accountName: accountName,
        accountNumber: accountNumber ?? this.accountNumber,
        routingNumber: routingNumber ?? this.routingNumber,
        provider: provider,
        mfsNumber: mfsNumber ?? this.mfsNumber,
        accountKind: accountKind,
        accountHolder: accountHolder,
        instructions: instructions,
      );

  @override
  List<Object?> get props => [
        type, label, bankName, branchName, accountName, accountNumber, routingNumber, provider,
        mfsNumber, accountKind, accountHolder, instructions,
      ];
}
