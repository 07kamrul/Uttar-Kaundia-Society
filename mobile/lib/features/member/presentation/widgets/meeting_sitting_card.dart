import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/resolution_book_entities.dart';
import '../bloc/resolution_book_detail_bloc.dart';
import 'meeting_detail_sections.dart' show meetingDate;
import 'meeting_vote_controls.dart' show MeetingActionError;
import 'member_ui.dart';

/// The formal side of a sitting: its type, scheduled start, notice and
/// quorum, with the two jobs of a meeting manager (complete, publish).
class MeetingSittingCard extends StatefulWidget {
  const MeetingSittingCard({
    super.key,
    required this.state,
    required this.canManage,
    required this.onComplete,
    required this.onPublish,
  });

  final ResolutionBookDetailState state;
  final bool canManage;
  final ValueChanged<bool> onComplete;
  final ValueChanged<bool> onPublish;

  @override
  State<MeetingSittingCard> createState() => _MeetingSittingCardState();
}

class _MeetingSittingCardState extends State<MeetingSittingCard> {
  bool _acknowledged = false;
  bool _force = false;
  bool _startMissing = false;

  ResolutionBookDetailState get _state => widget.state;
  MeetingDetail get _meeting => widget.state.meeting!;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final m = _meeting;
    String when(String? iso) => iso == null ? loc.rbDetailNotSet : meetingDate(loc, iso, withTime: true);
    return AppCard(
      title: loc.rbDetailQuorumTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailRow(
            label: loc.rbFormCouncilType,
            value: councilTypeLabel(m.councilType, loc),
            icon: Icons.groups_outlined,
          ),
          if (m.scheduledStartAt != null)
            DetailRow(label: loc.rbFormScheduledStart, value: when(m.scheduledStartAt), icon: Icons.schedule),
          DetailRow(
            label: loc.rbDetailNoticePublished,
            value: when(m.noticePublishedAt),
            icon: Icons.campaign_outlined,
          ),
          const Divider(height: 24),
          ..._quorum(context, loc),
          if (widget.canManage && m.status == MeetingStatus.scheduled) ..._complete(loc),
          if (widget.canManage && m.noticePublishedAt == null) ..._notice(context, loc),
        ],
      ),
    );
  }

  List<Widget> _quorum(BuildContext context, AppLocalizations loc) {
    final m = _meeting;
    String n(int? v) => v == null ? '—' : bnNumber(v, locale: loc.localeName);
    if (m.quorumPresent != null) {
      return [
        Text(loc.rbDetailQuorumRecorded(n(m.quorumPresent), n(m.quorumRequired))),
        if (m.quorumAcknowledged)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(label: loc.rbDetailQuorumAcknowledged, kind: StatusKind.pending),
            ),
          ),
      ];
    }
    return [
      Text(loc.rbDetailQuorumCurrent(n(m.attendancePresent), n(_state.quorumRequired))),
      if (_state.isBelowQuorum && m.status == MeetingStatus.scheduled)
        NoticeBanner(tone: NoticeTone.warning, message: loc.rbDetailBelowQuorum),
    ];
  }

  List<Widget> _complete(AppLocalizations loc) {
    final refused = _state.isConflict(MeetingAction.complete);
    final needsAcknowledgement = _state.isBelowQuorum || refused;
    final error = _state.errorOf(MeetingAction.complete);
    return [
      if (error != null) MeetingActionError(refused ? loc.rbFormQuorumRejected : apiErrorMessage(loc, error)),
      if (needsAcknowledgement)
        _Tick(
          key: const Key('acknowledgeNoQuorum'),
          label: loc.rbDetailAcknowledgeNoQuorum,
          value: _acknowledged,
          onChanged: (v) => setState(() => _acknowledged = v),
        ),
      const SizedBox(height: 8),
      AppButton(
        key: const Key('completeMeeting'),
        label: loc.rbDetailCompleteMeeting,
        icon: Icons.task_alt,
        loading: _state.busyAction == MeetingAction.complete,
        onPressed: needsAcknowledgement && !_acknowledged
            ? null
            : () => widget.onComplete(needsAcknowledgement && _acknowledged),
      ),
    ];
  }

  void _publish() {
    final missing = _meeting.scheduledStartAt == null;
    setState(() => _startMissing = missing);
    if (!missing) widget.onPublish(_force);
  }

  List<Widget> _notice(BuildContext context, AppLocalizations loc) {
    final tooLate = _state.isConflict(MeetingAction.notice);
    final error = _state.errorOf(MeetingAction.notice);
    return [
      const Divider(height: 32),
      Text(loc.rbDetailNoticeTitle, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 4),
      Text(loc.rbDetailNoticeRule, style: Theme.of(context).textTheme.bodySmall),
      if (_startMissing) MeetingActionError(loc.rbDetailNoticeNeedsStart),
      if (error != null) MeetingActionError(tooLate ? loc.rbDetailNoticeTooLate : apiErrorMessage(loc, error)),
      if (tooLate) ...[
        _Tick(
          key: const Key('noticeOverride'),
          label: loc.rbDetailNoticeOverride,
          value: _force,
          onChanged: (v) => setState(() => _force = v),
        ),
        Text(loc.rbDetailOverrideAuditWarning, style: Theme.of(context).textTheme.bodySmall),
      ],
      const SizedBox(height: 8),
      AppButton(
        key: const Key('publishNotice'),
        label: loc.rbDetailPublishNotice,
        icon: Icons.campaign_outlined,
        variant: AppButtonVariant.secondary,
        loading: _state.busyAction == MeetingAction.notice,
        onPressed: tooLate && !_force ? null : _publish,
      ),
    ];
  }
}

class _Tick extends StatelessWidget {
  const _Tick({super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(label),
        value: value,
        onChanged: (v) => onChanged(v ?? false),
      );
}

String councilTypeLabel(CouncilType type, AppLocalizations loc) => switch (type) {
      CouncilType.executive => loc.rbCouncilTypeExecutive,
      CouncilType.standing => loc.rbCouncilTypeStanding,
      CouncilType.agm => loc.rbCouncilTypeAgm,
      CouncilType.emergency => loc.rbCouncilTypeEmergency,
    };
