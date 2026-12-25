import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/admin_repository.dart';
import '../../domain/admin_entities.dart';
import '../../domain/fee_rate_logic.dart';
import '../../domain/fee_type_entities.dart';
import '../../domain/finance_rules.dart';

class FeeRateWizardState extends Equatable {
  const FeeRateWizardState({
    required this.date,
    this.step = 1,
    this.key,
    this.fee,
    this.amountText = '',
    this.history = const [],
    this.current,
    this.blocked = false,
    this.scheduled,
    this.historyFailed = false,
    this.loadingHistory = false,
    this.saving = false,
    this.done = false,
    this.error,
  });

  /// 1 = fee + amount, 2 = effective date, 3 = confirm.
  final int step;
  final String? key;

  /// The chosen fee, when it came from the catalogue.
  final AdminFeeType? fee;
  final String amountText;
  final DateTime date;
  final List<FeeSetting> history;
  final FeeSetting? current;

  /// A future-dated version already exists.
  final bool blocked;

  /// That version.
  final FeeSetting? scheduled;
  final bool historyFailed;
  final bool loadingHistory;
  final bool saving;
  final bool done;
  final Object? error;

  num? get amount => parseFinanceAmount(amountText);

  bool get isSameAsCurrent => amount != null && current?.value == amount;

  bool get canNext =>
      step == 1 && key != null && !loadingHistory && !historyFailed && !blocked && amount != null && !isSameAsCurrent;

  FeeRateWizardState copyWith({
    int? step,
    String? key,
    AdminFeeType? Function()? fee,
    String? amountText,
    DateTime? date,
    List<FeeSetting>? history,
    FeeSetting? Function()? current,
    bool? blocked,
    FeeSetting? Function()? scheduled,
    bool? historyFailed,
    bool? loadingHistory,
    bool? saving,
    bool? done,
    Object? Function()? error,
  }) =>
      FeeRateWizardState(
        step: step ?? this.step,
        key: key ?? this.key,
        fee: fee == null ? this.fee : fee(),
        amountText: amountText ?? this.amountText,
        date: date ?? this.date,
        history: history ?? this.history,
        current: current == null ? this.current : current(),
        blocked: blocked ?? this.blocked,
        scheduled: scheduled == null ? this.scheduled : scheduled(),
        historyFailed: historyFailed ?? this.historyFailed,
        loadingHistory: loadingHistory ?? this.loadingHistory,
        saving: saving ?? this.saving,
        done: done ?? this.done,
        error: error == null ? this.error : error(),
      );

  @override
  List<Object?> get props =>
      [
        step,
        key,
        fee,
        amountText,
        date,
        history,
        current,
        blocked,
        scheduled,
        historyFailed,
        loadingHistory,
        saving,
        done,
        error,
      ];
}

/// Fee-rate wizard (flag fee_wizard): fee + new amount, effective date,
/// confirm. Uses the existing endpoints only.
class FeeRateWizardCubit extends Cubit<FeeRateWizardState> {
  FeeRateWizardCubit({required AdminRepository repository, DateTime Function()? now})
      : _repository = repository,
        _now = now ?? DateTime.now,
        super(FeeRateWizardState(date: _today((now ?? DateTime.now)())));

  final AdminRepository _repository;
  final DateTime Function() _now;

  static DateTime _today(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Loads the rates of [key] again after a failure.
  Future<void> retryHistory() async {
    final key = state.key;
    if (key != null) await selectKey(key, fee: state.fee);
  }

  /// [fee] supplies the unit and group of a fee that has no rate yet.
  Future<void> selectKey(String key, {AdminFeeType? fee}) async {
    emit(state.copyWith(
      key: key,
      amountText: key == state.key ? null : '',
      fee: () => fee,
      history: const [],
      scheduled: () => null,
      historyFailed: false,
      loadingHistory: true,
      blocked: false,
      current: () => null,
      error: () => null,
      done: false,
    ));
    try {
      final history = await _repository.getFeeSettingHistory(key);
      if (isClosed || state.key != key) return;
      final today = _today(_now());
      emit(state.copyWith(
        history: history,
        loadingHistory: false,
        current: () => currentRate(history, today),
        blocked: hasFutureVersion(history, today),
        scheduled: () => scheduledRate(history, today),
      ));
    } catch (_) {
      if (isClosed || state.key != key) return;
      emit(state.copyWith(loadingHistory: false, historyFailed: true));
    }
  }

  void setAmount(String text) => emit(state.copyWith(amountText: text));

  void setDate(DateTime date) {
    if (!isEffectiveDateAllowed(date, _today(_now()))) return;
    emit(state.copyWith(date: DateTime(date.year, date.month, date.day)));
  }

  void next() {
    if (state.step == 1 && state.canNext) {
      emit(state.copyWith(step: 2));
    } else if (state.step == 2) {
      emit(state.copyWith(step: 3));
    }
  }

  void back() {
    if (state.step > 1 && !state.saving) emit(state.copyWith(step: state.step - 1, error: () => null));
  }

  /// Back to a clean step 1 (after a successful save).
  void reset() => emit(FeeRateWizardState(date: _today(_now())));

  Future<void> confirm() async {
    final key = state.key;
    final amount = state.amount;
    final current = state.current;
    if (state.step != 3 || state.saving || state.done || key == null || amount == null) return;
    emit(state.copyWith(saving: true, error: () => null));
    try {
      await _repository.createFeeSettingVersion(
        key: key,
        value: amount,
        unit: state.fee?.unit.name ?? current?.unit,
        startDate: isoDay(state.date),
        feeCategory: state.fee?.group.name ?? current?.feeCategory,
      );
      if (isClosed) return;
      emit(state.copyWith(saving: false, done: true));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(saving: false, error: () => e));
    }
  }
}
