import 'package:flutter/material.dart';

import '../../../../core/network/api_error_messages.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/download_utils.dart';
import '../../../../shared/widgets/download_button.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/domain/governance_entities.dart';
import '../../../governance/pages/amendment_widgets.dart' show AmendmentBadges;
import '../../../governance/pages/governance_widgets.dart' show govDate, govNumber;
import '../../data/amendments_admin_repository.dart';
import '../bloc/amendments_admin_cubit.dart';
import 'membership_governance_widgets.dart' show GovernanceError;
import 'row_decision_view.dart';
import 'vote_tally_dialog.dart';

/// One proposal: what it wants, and while it is open the way to a decision.
class AmendmentAdminCard extends StatefulWidget {
  const AmendmentAdminCard({
    super.key,
    required this.proposal,
    required this.meetings,
    required this.cubit,
    required this.openFile,
  });

  final AmendmentProposal proposal;
  final List<AmendmentMeeting> meetings;
  final AmendmentsAdminCubit cubit;
  final FileOpener openFile;

  @override
  State<AmendmentAdminCard> createState() => _AmendmentAdminCardState();
}

class _AmendmentAdminCardState extends State<AmendmentAdminCard> {
  int? _meetingId;
  bool _isTextOpen = false;

  AmendmentProposal get _p => widget.proposal;
  AmendmentsAdminCubit get _cubit => widget.cubit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = _cubit.errorOf(_p.id);
    return AppCard(
      key: Key('amendment_${_p.id}'),
      title: _p.title,
      margin: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ..._summary(l),
        if (error != null) ...[const SizedBox(height: 8), GovernanceError(apiErrorMessage(l, error))],
        if (_p.isOpen) ...[const SizedBox(height: 12), ..._work(l)],
        if (_p.status == 'adopted') ...[const SizedBox(height: 8), _certificate(l)],
      ]),
    );
  }

  List<Widget> _summary(AppLocalizations l) {
    final small = Theme.of(context).textTheme.bodySmall;
    return [
      Text(_p.proposalNo, style: small),
      Text(l.amendmentsProposedBy(_p.proposedByMemberName ?? l.navAdmin), style: small),
      if (_p.meetingNo != null) Text(l.amendmentsMeetingRef(_p.meetingNo!), style: small),
      const SizedBox(height: 8),
      AmendmentBadges(_p),
      const SizedBox(height: 8),
      Text(_p.rationale),
      if (_p.votesFor != null)
        Text(l.amendmentsVotesLine(
          govNumber(context, _p.votesFor!),
          govNumber(context, _p.votesAgainst ?? 0),
          govNumber(context, _p.votesAbstain ?? 0),
        )),
      if ((_p.decisionNote ?? '').isNotEmpty) DetailRow(label: l.amendmentsDecisionNote, value: _p.decisionNote!),
      // Adopting puts this text in place of the constitution: let it be read.
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          key: Key('amendmentText_${_p.id}'),
          onPressed: () => setState(() => _isTextOpen = !_isTextOpen),
          icon: Icon(_isTextOpen ? Icons.expand_less : Icons.expand_more),
          label: Text(l.amendmentsProposedText),
        ),
      ),
      if (_isTextOpen) Text(_p.proposedText),
    ];
  }

  List<Widget> _work(AppLocalizations l) => [
        if (widget.meetings.isEmpty) Text(l.amendmentsMeetingsUnavailable) else _meetingField(l),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (widget.meetings.isNotEmpty)
            AppButton(
              key: Key('amendmentSchedule_${_p.id}'),
              label: l.amendmentsSchedule,
              icon: Icons.event_available_outlined,
              variant: AppButtonVariant.secondary,
              loading: _cubit.isSaving(_p.id),
              onPressed: _cubit.isLocked || _meetingId == null ? null : _schedule,
            ),
          if (_p.canRecordVotes)
            AppButton(
              key: Key('amendmentVotes_${_p.id}'),
              label: l.amendmentsRecordVotes,
              icon: Icons.how_to_vote_outlined,
              onPressed: _cubit.isLocked ? null : _recordVotes,
            ),
          AppButton(
            key: Key('amendmentReject_${_p.id}'),
            label: l.amendmentsReject,
            icon: Icons.close,
            variant: AppButtonVariant.secondary,
            onPressed: _cubit.isLocked ? null : _reject,
          ),
        ]),
      ];

  Widget _meetingField(AppLocalizations l) => DropdownButtonFormField<int>(
        key: Key('amendmentMeeting_${_p.id}'),
        // A chosen meeting may be gone after the lists were read again.
        initialValue: widget.meetings.any((m) => m.id == _meetingId) ? _meetingId : null,
        isExpanded: true,
        itemHeight: null,
        decoration: InputDecoration(labelText: l.amendmentsPickMeeting),
        items: [
          for (final m in widget.meetings)
            DropdownMenuItem(value: m.id, enabled: m.isNoticed, child: Text(_meetingLabel(l, m))),
        ],
        onChanged: _cubit.isLocked ? null : (id) => setState(() => _meetingId = id),
      );

  String _meetingLabel(AppLocalizations l, AmendmentMeeting m) =>
      '${m.meetingNo} (${govDate(context, m.date)})${m.isNoticed ? '' : ' — ${l.amendmentsMeetingNotNoticed}'}';

  Widget _certificate(AppLocalizations l) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: DownloadButton(
          key: Key('amendmentCertificate_${_p.id}'),
          label: l.amendmentsCertificate,
          fetch: () => _cubit.repository.certificate(_p.id),
          fileName: '${_p.proposalNo}-certificate.pdf',
          failedMessage: l.memberProfileDownloadFailed,
          openFile: widget.openFile,
        ),
      );

  Future<void> _schedule() => _cubit.attachMeeting(_p.id, _meetingId!);

  Future<void> _recordVotes() {
    final l = AppLocalizations.of(context);
    final hint = _p.requiredMajority == 'four_fifths' ? l.amendmentsFourFifthsHint : l.amendmentsSimpleHint;
    final id = _p.id;
    return showVoteTallyDialog(
      context,
      majorityHint: hint,
      onSubmit: (votes) async {
        final error = await _cubit.decideVotes(id, votes);
        if (error == null) return null;
        // The same 409 means "no majority" or "already decided": the list was
        // read again meanwhile and knows which.
        final isStillOpen = _cubit.state.data?.proposals.any((p) => p.id == id && p.canRecordVotes) ?? false;
        final isMajorityMissed = error is ApiException && error.statusCode == 409 && isStillOpen;
        return isMajorityMissed ? hint : apiErrorMessage(l, error);
      },
    );
  }

  Future<void> _reject() {
    final l = AppLocalizations.of(context);
    final id = _p.id;
    return askDecisionText(
      context,
      action: l.amendmentsReject,
      label: l.amendmentsRejectReason,
      warning: l.amendmentsRejectWarning,
      send: (reason) => _cubit.reject(id, reason),
    );
  }
}
