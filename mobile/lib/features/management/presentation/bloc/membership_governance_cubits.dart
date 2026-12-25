import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../governance/domain/membership_entities.dart';
import '../../data/membership_governance_repository.dart';
import 'row_decision_cubit.dart';

/// What gets written in the record as the decision. Stored data shared with the
/// web app and mailed to the member, not screen text, so never translated.
const _suspensionConfirmed = 'সাসপেনশন নিশ্চিত';
const _terminationConfirmed = 'বহিষ্কার নিশ্চিত';
const _actionDropped = 'মামলা খারিজ';

/// One tab of the governance page: its rows and the decision being saved.
abstract class GovernanceListCubit<T> extends RowDecisionCubit<List<T>> {
  GovernanceListCubit(this.repository);

  final MembershipGovernanceRepository repository;

  /// How many rows there are; null while that is not known.
  int? get count => state.loadError == null ? state.data?.length : null;
}

class WaiverDecisionsCubit extends GovernanceListCubit<FeeWaiver> {
  WaiverDecisionsCubit(super.repository);

  @override
  Future<List<FeeWaiver>> fetch() => repository.waivers();

  Future<bool> decideWaiver(FeeWaiver waiver, {required bool approve}) =>
      decide(waiver.id, () => repository.decideWaiver(waiver.id, approve: approve));
}

class MembershipActionsCubit extends GovernanceListCubit<MembershipAction> {
  MembershipActionsCubit(super.repository);

  @override
  Future<List<MembershipAction>> fetch() => repository.actions();

  Future<bool> confirmAction(MembershipAction action) =>
      _close(action, action.isTermination ? _terminationConfirmed : _suspensionConfirmed, confirm: true);

  Future<bool> dropAction(MembershipAction action) => _close(action, _actionDropped, confirm: false);

  Future<bool> _close(MembershipAction action, String decision, {required bool confirm}) =>
      decide(action.id, () => repository.decideAction(action.id, decision: decision, confirm: confirm));

  Future<bool> cancelAction(MembershipAction action) => decide(action.id, () => repository.cancelAction(action.id));

  /// Null when it failed.
  Future<NoticeOutcome?> markNoticed(MembershipAction action) async {
    NoticeOutcome? outcome;
    await decide(action.id, () async => outcome = _outcome(emailed: await repository.markNoticed(action.id)));
    return outcome;
  }

  String? nameOf(int memberId) =>
      state.data?.where((a) => a.memberId == memberId).map((a) => a.memberName).nonNulls.firstOrNull;
}

class AppealReviewersCubit extends GovernanceListCubit<MembershipAppeal> {
  AppealReviewersCubit(super.repository);

  @override
  Future<List<MembershipAppeal>> fetch() => repository.appeals();

  Future<bool> assign(MembershipAppeal appeal, int reviewerAdminId) =>
      decide(appeal.id, () => repository.assignAppeal(appeal.id, reviewerAdminId));
}

class CorrectionDecisionsCubit extends GovernanceListCubit<DataCorrection> {
  CorrectionDecisionsCubit(super.repository);

  @override
  Future<List<DataCorrection>> fetch() => repository.corrections();

  Future<bool> decideCorrection(DataCorrection request, {required bool apply}) =>
      decide(request.id, () => repository.decideCorrection(request.id, apply: apply));
}

class ArrearsCubit extends GovernanceListCubit<ArrearItem> {
  ArrearsCubit(super.repository);

  @override
  Future<List<ArrearItem>> fetch() => repository.arrears();

  String? nameOf(int memberId) =>
      state.data?.where((item) => item.memberId == memberId).map((item) => item.fullName).firstOrNull;
}

/// Sums over every member, not only the ones on screen.
class ArrearTotals {
  const ArrearTotals({required this.expected, required this.paid, required this.due});

  factory ArrearTotals.of(List<ArrearItem> items) => ArrearTotals(
        expected: items.fold(0, (sum, i) => sum + i.expectedAmount),
        paid: items.fold(0, (sum, i) => sum + i.paidAmount),
        due: items.fold(0, (sum, i) => sum + i.arrearsAmount),
      );

  final num expected;
  final num paid;
  final num due;
}

/// A notice is on record in both cases; only the e-mail may have failed.
enum NoticeOutcome { emailed, notEmailed }

NoticeOutcome _outcome({required bool emailed}) => emailed ? NoticeOutcome.emailed : NoticeOutcome.notEmailed;

class SuspensionNoticeState {
  const SuspensionNoticeState({this.isSending = false, this.error, this.outcome});

  final bool isSending;
  final Object? error;
  final NoticeOutcome? outcome;
}

/// The "written notice" form.
class SuspensionNoticeCubit extends Cubit<SuspensionNoticeState> {
  SuspensionNoticeCubit(this._repository) : super(const SuspensionNoticeState());

  final MembershipGovernanceRepository _repository;

  Future<bool> send({required int memberId, required String reason}) async {
    if (state.isSending) return false;
    emit(const SuspensionNoticeState(isSending: true));
    try {
      final emailed = await _repository.sendNotice(memberId: memberId, reason: reason);
      if (!isClosed) emit(SuspensionNoticeState(outcome: _outcome(emailed: emailed)));
      return true;
    } catch (e) {
      if (!isClosed) emit(SuspensionNoticeState(error: e));
      return false;
    }
  }
}
