import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/feature_flags/feature_flag.dart';
import '../../../../core/feature_flags/feature_flag_builder.dart' show flagEnabled;
import '../../../../shared/widgets/payment_method_widgets.dart' show accountsFor, firstAccountId;
import '../../../registration/domain/registration_form.dart' show PaymentMethod, PaymentMethodX;
import '../../data/payments_repository.dart';
import '../../domain/merged_payment_entities.dart';
import '../../domain/payment_entities.dart';

/// Transaction ids / receipt numbers: same rule as the installment pay dialog.
final RegExp _referencePattern = RegExp(r'^[A-Za-z0-9\-_/ ]{4,64}$');

/// What the member typed for one ticked fee type.
class FeeSelection extends Equatable {
  const FeeSelection({this.amount, this.extraHeads = 0});

  /// Variable (custom amount) types only.
  final num? amount;

  /// Picnic only.
  final int extraHeads;

  FeeSelection copyWith({num? amount, bool clearAmount = false, int? extraHeads}) => FeeSelection(
        amount: clearAmount ? null : (amount ?? this.amount),
        extraHeads: extraHeads ?? this.extraHeads,
      );

  @override
  List<Object?> get props => [amount, extraHeads];
}

class PayFlowFailure extends Equatable {
  const PayFlowFailure({required this.label, required this.error});

  final String label;
  final Object error;

  @override
  List<Object?> get props => [label, error];
}

/// Outcome of one submit round: one "job" per request sent.
class PayFlowResult extends Equatable {
  const PayFlowResult({required this.total, required this.ok, required this.failures});

  final int total;
  final int ok;
  final List<PayFlowFailure> failures;

  bool get allOk => failures.isEmpty;

  @override
  List<Object?> get props => [total, ok, failures];
}

class PayFlowState extends Equatable {
  const PayFlowState({
    required this.summary,
    required this.step,
    required this.selectedDues,
    required this.selectedFees,
    required this.method,
    required this.reference,
    required this.paidOn,
    required this.proof,
    required this.submitting,
    required this.result,
    this.accountId,
  });

  final PaymentSummary summary;

  /// 1 = what are you paying for, 2 = how did you pay (+ confirm).
  final int step;
  final Set<String> selectedDues;
  final Map<String, FeeSelection> selectedFees;
  final PaymentMethod? method;

  /// Society account the money went to; null for cash.
  final int? accountId;
  final String reference;
  final DateTime paidOn;
  final ProofFile? proof;
  final bool submitting;
  final PayFlowResult? result;

  OtherFeeType? feeType(String key) {
    for (final f in summary.payableFeeTypes) {
      if (f.key == key) return f;
    }
    return null;
  }

  Iterable<PaymentDue> get tickedDues => summary.dues.where((d) => selectedDues.contains(d.key));

  num feeAmount(String key) {
    final type = feeType(key);
    final sel = selectedFees[key];
    if (type == null || sel == null) return 0;
    if (type.isPicnic) return (type.headFee ?? 0) + sel.extraHeads * (type.additionalHeadFee ?? 0);
    if (type.isVariable) return sel.amount ?? 0;
    return type.amount ?? 0;
  }

  bool get _feesValid => selectedFees.keys.every((k) => feeAmount(k) > 0);

  num get total =>
      tickedDues.fold<num>(0, (sum, d) => sum + d.amount) +
      selectedFees.keys.fold<num>(0, (sum, k) => sum + feeAmount(k));

  bool get hasSelection => selectedDues.isNotEmpty || selectedFees.isNotEmpty;

  bool get canGoNext => hasSelection && _feesValid;

  bool get referenceIsTrxId => method?.usesTransactionId ?? true;

  bool get isReferenceValid => _referencePattern.hasMatch(reference.trim());

  bool get canSubmit => step == 2 && !submitting && canGoNext && method != null && _accountChosen && isReferenceValid;

  /// The server books installments only into a society account, so cash is
  /// refused as soon as one is ticked.
  bool get cashAllowed => tickedDues.every((d) => d.kind != PaymentKind.installment);

  bool get _accountChosen => method == PaymentMethod.cash
      ? cashAllowed
      : accountsFor(method, summary.accounts).any((a) => a.id == accountId);

  PayFlowState copyWith({
    int? step,
    Set<String>? selectedDues,
    Map<String, FeeSelection>? selectedFees,
    PaymentMethod? method,
    bool clearMethod = false,
    int? Function()? accountId,
    String? reference,
    DateTime? paidOn,
    ProofFile? proof,
    bool clearProof = false,
    bool? submitting,
    PayFlowResult? result,
    bool clearResult = false,
  }) =>
      PayFlowState(
        summary: summary,
        step: step ?? this.step,
        selectedDues: selectedDues ?? this.selectedDues,
        selectedFees: selectedFees ?? this.selectedFees,
        method: clearMethod ? null : method ?? this.method,
        accountId: accountId == null ? this.accountId : accountId(),
        reference: reference ?? this.reference,
        paidOn: paidOn ?? this.paidOn,
        proof: clearProof ? null : (proof ?? this.proof),
        submitting: submitting ?? this.submitting,
        result: clearResult ? null : (result ?? this.result),
      );

  @override
  List<Object?> get props => [
        summary, step, selectedDues, selectedFees, method, accountId, reference, paidOn, proof, submitting, result,
      ];
}

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// State machine of the merged pay flow. Pure logic: the sheet only renders it.
class PayFlowCubit extends Cubit<PayFlowState> {
  PayFlowCubit({
    required PaymentSummary summary,
    required PaymentsRepository repository,
    DateTime Function()? now,
    PaymentKind? preselectKind,
    String? preselectFee,
    bool? verifyOtherFees,
  })  : _repository = repository,
        _verifyOtherFees = verifyOtherFees ?? flagEnabled(FeatureFlag.payVerifyOtherFees),
        super(_initial(summary, (now ?? DateTime.now)(), preselectKind, preselectFee));

  final PaymentsRepository _repository;

  /// pay_verify_other_fees: the screenshot goes to the new pending payment.
  final bool _verifyOtherFees;
  int _okTotal = 0;

  /// True once at least one request went through (even if others failed), so
  /// the caller knows to reload.
  bool get anySucceeded => _okTotal > 0;

  /// Everything due is pre-ticked; a pay link narrows that to its [kind] / [fee].
  static PayFlowState _initial(PaymentSummary summary, DateTime now, PaymentKind? kind, String? fee) {
    final wantsFees = fee != null || kind == PaymentKind.otherFee;
    final fees = {
      if (wantsFees)
        for (final f in summary.payableFeeTypes)
          if (fee == null || f.key == fee) f.key: const FeeSelection(),
    };
    return PayFlowState(
      summary: summary,
      step: 1,
      selectedDues: {
        if (fees.isEmpty)
          for (final d in summary.dues)
            if (!d.pending && (kind == null || d.kind == kind)) d.key,
      },
      selectedFees: fees,
      method: null,
      reference: '',
      paidOn: DateTime(now.year, now.month, now.day),
      proof: null,
      submitting: false,
      result: null,
    );
  }

  /// The payment is already saved, so a failed upload never fails the item.
  Future<void> _attachProof(int? paymentId, ProofFile? proof) async {
    if (!_verifyOtherFees || paymentId == null || proof == null) return;
    try {
      await _repository.uploadOtherFeeProof(paymentId, proof);
    } catch (_) {}
  }

  void toggleDue(PaymentDue due) {
    if (due.pending || state.submitting) return;
    final next = {...state.selectedDues};
    if (!next.remove(due.key)) next.add(due.key);
    final changed = state.copyWith(selectedDues: next);
    // An installment cannot be paid in cash: choose again in step 2.
    final isCashRefused = changed.method == PaymentMethod.cash && !changed.cashAllowed;
    emit(isCashRefused ? changed.copyWith(clearMethod: true) : changed);
  }

  void toggleFee(String key) {
    if (state.submitting || state.feeType(key) == null) return;
    final next = {...state.selectedFees};
    if (next.remove(key) == null) next[key] = const FeeSelection();
    emit(state.copyWith(selectedFees: next));
  }

  void setFeeAmount(String key, num? amount) {
    final current = state.selectedFees[key];
    if (current == null) return;
    emit(state.copyWith(
      selectedFees: {...state.selectedFees, key: current.copyWith(amount: amount, clearAmount: amount == null)},
    ));
  }

  void setExtraHeads(String key, int heads) {
    final current = state.selectedFees[key];
    if (current == null) return;
    emit(state.copyWith(selectedFees: {...state.selectedFees, key: current.copyWith(extraHeads: heads < 0 ? 0 : heads)}));
  }

  void next() {
    if (state.step == 1 && state.canGoNext) emit(state.copyWith(step: 2, clearResult: true));
  }

  void back() {
    if (state.step == 2 && !state.submitting) emit(state.copyWith(step: 1, clearResult: true));
  }

  /// Picking a method picks its first active account, when it has one.
  void selectMethod(PaymentMethod method) => emit(state.copyWith(
        method: method,
        accountId: () => firstAccountId(method, state.summary.accounts),
      ));

  void selectAccount(int id) => emit(state.copyWith(accountId: () => id));

  void setReference(String value) => emit(state.copyWith(reference: value));

  void setPaidOn(DateTime date) => emit(state.copyWith(paidOn: DateTime(date.year, date.month, date.day)));

  void setProof(ProofFile? proof) => emit(state.copyWith(proof: proof, clearProof: proof == null));

  /// Sends one request per kind (installments together; each share and fee on
  /// its own). Succeeded items leave the selection; failed ones stay selected
  /// so the member can retry just those.
  Future<void> submit() async {
    if (!state.canSubmit) return;
    final method = state.method!.canonicalKey;
    final accountId = state.accountId;
    final reference = state.reference.trim();
    final paidOn = _isoDate(state.paidOn);
    final proof = state.proof;
    emit(state.copyWith(submitting: true, clearResult: true));

    final remainingDues = {...state.selectedDues};
    final remainingFees = {...state.selectedFees};
    final failures = <PayFlowFailure>[];
    var ok = 0;
    var total = 0;

    Future<void> run(String label, Future<void> Function() send, void Function() onOk) async {
      total++;
      try {
        await send();
        ok++;
        onOk();
      } catch (e) {
        failures.add(PayFlowFailure(label: label, error: e));
      }
    }

    final dues = state.tickedDues.toList();
    final installments = dues.where((d) => d.kind == PaymentKind.installment).toList();
    if (installments.isNotEmpty) {
      await run(
        installments.map((d) => d.title).join(', '),
        () => _repository.submitInstallments(PaymentSubmission(
          installmentIds: [for (final d in installments) d.refId],
          method: method,
          paymentAccountId: accountId,
          transactionRef: reference,
          paidOn: paidOn,
          proof: proof,
        )),
        () => remainingDues.removeAll(installments.map((d) => d.key)),
      );
    }
    for (final share in dues.where((d) => d.kind == PaymentKind.costShare)) {
      await run(
        share.title,
        () async {
          await _repository.submitCostShare(CostSharePaymentSubmission(
            shareId: share.refId,
            amount: share.amount,
            method: method,
            transactionRef: reference,
            paidOn: paidOn,
            proof: proof,
          ));
        },
        () => remainingDues.remove(share.key),
      );
    }
    for (final entry in state.selectedFees.entries) {
      final type = state.feeType(entry.key);
      if (type == null) continue;
      await run(
        type.label,
        () async {
          final id = await _repository.submitOtherFee(OtherFeePaymentSubmission(
            feeType: type.key,
            paymentDate: paidOn,
            paymentMethod: method,
            paymentAccountId: accountId,
            receiptNo: reference,
            amount: type.isVariable ? entry.value.amount : null,
            additionalHeads: type.isPicnic ? entry.value.extraHeads : null,
          ));
          await _attachProof(id, proof);
        },
        () => remainingFees.remove(entry.key),
      );
    }

    _okTotal += ok;
    if (isClosed) return;
    emit(state.copyWith(
      submitting: false,
      selectedDues: remainingDues,
      selectedFees: remainingFees,
      result: PayFlowResult(total: total, ok: ok, failures: failures),
    ));
  }
}
