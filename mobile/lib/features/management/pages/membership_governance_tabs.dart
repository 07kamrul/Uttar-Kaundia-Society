import 'package:flutter/material.dart';

import '../../../core/format/bn_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/domain/membership_entities.dart';
import '../../governance/pages/governance_labels.dart' show GovTone;
import '../../governance/pages/governance_widgets.dart' show GovBadge, govDate;
import '../../governance/pages/membership_labels.dart';
import '../../member/presentation/widgets/member_ui.dart' show PagerBar;
import '../presentation/bloc/membership_governance_cubits.dart';
import '../presentation/widgets/management_page_kit.dart' show CardGrid;
import '../presentation/widgets/management_widgets.dart' show ManagementStat, ManagementStatSummary;
import '../presentation/widgets/membership_governance_widgets.dart';

/// Fee waiver and instalment requests: approve or reject the open ones.
class WaiversTab extends StatelessWidget {
  const WaiversTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GovernanceTabFrame<WaiverDecisionsCubit, FeeWaiver>(
      title: l.membershipGovernanceWaiversTitle,
      subtitle: l.membershipGovernanceWaiversSub,
      emptyText: l.membershipGovernanceEmptyWaivers,
      rows: (context, cubit, waivers) => [
        CardGrid(children: [for (final w in waivers) _row(context, cubit, w)]),
      ],
    );
  }

  Widget _row(BuildContext context, WaiverDecisionsCubit cubit, FeeWaiver w) {
    final l = AppLocalizations.of(context);
    final months = w.type == 'installment' && (w.months ?? 0) > 0
        ? ' · ${bnNumber(w.months!, locale: l.localeName)} ${l.membershipGovernanceWaiversMonthsShort}'
        : '';
    return GovernanceRowCard(
      key: Key('waiver_${w.id}'),
      heading: w.memberName ?? '',
      number: '#${bnNumber(w.memberId, locale: l.localeName)}',
      tone: membershipTone(w.status),
      status: waiverStatusText(l, w.status),
      facts: [
        DetailRow(label: l.membershipGovWaiversType, value: '${waiverTypeText(l, w.type)}$months'),
        DetailRow(label: l.membershipGovernanceActionsReason, value: w.reason),
        if (w.status != 'pending')
          DetailRow(label: l.membershipGovStatusesDecided, value: govDate(context, w.decidedAt)),
      ],
      error: cubit.row == w.id ? cubit.state.actionError : null,
      actions: [
        if (w.status == 'pending')
          ...decisionButtons(
            cubit,
            rowId: w.id,
            keys: ('waiverApprove_${w.id}', 'waiverReject_${w.id}'),
            labels: (l.membershipGovernanceApprove, l.membershipGovernanceReject),
            onYes: () => _decide(context, cubit, w, approve: true),
            onNo: () => _decide(context, cubit, w, approve: false),
          ),
      ],
    );
  }

  Future<void> _decide(BuildContext context, WaiverDecisionsCubit cubit, FeeWaiver w, {required bool approve}) async {
    final l = AppLocalizations.of(context);
    final yes = await confirmDecision(
      context,
      label: approve ? l.membershipGovernanceApprove : l.membershipGovernanceReject,
      message: l.membershipGovernanceDecideMessage(memberReference(l, w.memberName, w.memberId)),
      destructive: !approve,
    );
    if (yes) await cubit.decideWaiver(w, approve: approve);
  }
}

/// Requests to correct a member's data. "Applied" only closes the request.
class CorrectionsTab extends StatelessWidget {
  const CorrectionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GovernanceTabFrame<CorrectionDecisionsCubit, DataCorrection>(
      title: l.membershipGovernanceCorrectionsTitle,
      subtitle: l.membershipGovernanceCorrectionsSub,
      emptyText: l.membershipGovernanceEmptyCorrections,
      rows: (context, cubit, requests) => [
        CardGrid(children: [for (final r in requests) _row(context, cubit, r)]),
      ],
    );
  }

  Widget _row(BuildContext context, CorrectionDecisionsCubit cubit, DataCorrection r) {
    final l = AppLocalizations.of(context);
    return GovernanceRowCard(
      key: Key('correction_${r.id}'),
      heading: r.memberName ?? '',
      number: '#${bnNumber(r.memberId, locale: l.localeName)}',
      tone: membershipTone(r.status),
      status: correctionStatusText(l, r.status),
      facts: [
        // Both are the member's own words.
        DetailRow(label: l.membershipGovernanceCorrectionsField, value: r.field),
        DetailRow(label: l.myDataRequestedValue, value: r.requestedValue),
        DetailRow(label: l.membershipGovernanceActionsReason, value: r.reason),
        if (r.status != 'pending')
          DetailRow(label: l.membershipGovStatusesDecided, value: govDate(context, r.handledAt)),
      ],
      error: cubit.row == r.id ? cubit.state.actionError : null,
      actions: [
        if (r.status == 'pending')
          ...decisionButtons(
            cubit,
            rowId: r.id,
            keys: ('correctionApply_${r.id}', 'correctionReject_${r.id}'),
            labels: (l.membershipGovernanceCorrectionsApply, l.membershipGovernanceReject),
            onYes: () => _decide(context, cubit, r, apply: true),
            onNo: () => _decide(context, cubit, r, apply: false),
          ),
      ],
    );
  }

  Future<void> _decide(BuildContext context, CorrectionDecisionsCubit cubit, DataCorrection r,
      {required bool apply}) async {
    final l = AppLocalizations.of(context);
    final who = memberReference(l, r.memberName, r.memberId);
    final yes = await confirmDecision(
      context,
      label: apply ? l.membershipGovernanceCorrectionsApply : l.membershipGovernanceReject,
      message:
          apply ? l.membershipGovernanceCorrectionsApplyConfirm(who) : l.membershipGovernanceDecideMessage(who),
      destructive: !apply,
    );
    if (yes) await cubit.decideCorrection(r, apply: apply);
  }
}

/// The yes/no pair of an open request. Nothing can be pressed while a decision
/// is being saved or the list is being read.
List<Widget> decisionButtons(
  GovernanceListCubit<Object> cubit, {
  required int rowId,
  required (String, String) keys,
  required (String, String) labels,
  required VoidCallback onYes,
  required VoidCallback onNo,
}) {
  final state = cubit.state;
  final isLocked = state.busy || state.loading;
  return [
    AppButton(
      key: Key(keys.$1),
      label: labels.$1,
      icon: Icons.check,
      loading: state.busy && cubit.row == rowId,
      onPressed: isLocked ? null : onYes,
    ),
    AppButton(
      key: Key(keys.$2),
      label: labels.$2,
      icon: Icons.close,
      variant: AppButtonVariant.danger,
      onPressed: isLocked ? null : onNo,
    ),
  ];
}

/// What every member should have paid, has paid and still owes (read only).
class ArrearsTab extends StatefulWidget {
  const ArrearsTab({super.key});

  @override
  State<ArrearsTab> createState() => _ArrearsTabState();
}

class _ArrearsTabState extends State<ArrearsTab> {
  static const _pageSize = 20;
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GovernanceTabFrame<ArrearsCubit, ArrearItem>(
      title: l.membershipGovernanceArrearsTitle,
      subtitle: l.membershipGovernanceArrearsSub,
      emptyText: l.membershipGovernanceEmptyArrears,
      rows: (context, _, items) => [
        _totals(context, ArrearTotals.of(items)),
        ..._pageOf(context, items),
      ],
    );
  }

  Widget _totals(BuildContext context, ArrearTotals totals) {
    final l = AppLocalizations.of(context);
    String money(num value) => taka(value, locale: l.localeName);
    return ManagementStatSummary(stats: [
      ManagementStat(
        label: l.membershipGovernanceArrearsTotalExpected,
        value: money(totals.expected),
        icon: Icons.calendar_month_outlined,
      ),
      ManagementStat(
        label: l.membershipGovernanceArrearsTotalPaid,
        value: money(totals.paid),
        icon: Icons.check_circle_outline,
      ),
      ManagementStat(
        label: l.membershipGovernanceArrearsTotalDue,
        value: money(totals.due),
        icon: Icons.warning_amber_rounded,
        accent: totals.due > 0 ? Theme.of(context).colorScheme.error : null,
      ),
    ]);
  }

  List<Widget> _pageOf(BuildContext context, List<ArrearItem> items) {
    final l = AppLocalizations.of(context);
    final lastPage = (items.length - 1) ~/ _pageSize;
    final page = _page.clamp(0, lastPage);
    final start = page * _pageSize;
    final end = (start + _pageSize).clamp(0, items.length);
    String number(int n) => bnNumber(n, locale: l.localeName);
    return [
      CardGrid(children: [for (final item in items.sublist(start, end)) _ArrearCard(item)]),
      if (lastPage > 0)
        PagerBar(
          label: l.adminMembersListPaginationRange(number(start + 1), number(end), number(items.length)),
          previousTooltip: l.commonPreviousPage,
          nextTooltip: l.commonNextPage,
          onPrevious: page == 0 ? null : () => setState(() => _page = page - 1),
          onNext: page == lastPage ? null : () => setState(() => _page = page + 1),
        ),
    ];
  }
}

class _ArrearCard extends StatelessWidget {
  const _ArrearCard(this.item);

  final ArrearItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String money(num value) => taka(value, locale: l.localeName);
    return GovernanceRowCard(
      heading: item.fullName,
      number: '#${bnNumber(item.memberId, locale: l.localeName)}',
      facts: [
        Wrap(spacing: 24, runSpacing: 8, children: [
          _Figure(l.membershipGovernanceArrearsMonths, Text(bnNumber(item.monthsExpected, locale: l.localeName))),
          _Figure(l.membershipGovernanceArrearsExpected, Text(money(item.expectedAmount))),
          _Figure(l.membershipGovernanceArrearsPaid, Text(money(item.paidAmount))),
          _Figure(l.membershipGovernanceArrearsDue,
              GovBadge(item.inArrears ? GovTone.bad : GovTone.good, money(item.arrearsAmount))),
        ]),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value);

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          value,
        ]),
      );
}
