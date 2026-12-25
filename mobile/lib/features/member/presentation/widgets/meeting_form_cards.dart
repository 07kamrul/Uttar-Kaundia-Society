import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/resolution_book_entities.dart';
import '../bloc/resolution_book_form_bloc.dart';
import 'meeting_recordings_card.dart' show MeetingFilePicker, formatFileSize;
import 'meeting_sitting_card.dart' show councilTypeLabel;
import 'member_picker.dart';
import 'member_ui.dart';

const _agendaMax = 5000;
const _summaryMax = 8000;

/// Number, date, chair and status of the meeting.
class MeetingInfoCard extends StatelessWidget {
  const MeetingInfoCard({super.key, required this.state, required this.bloc});

  final ResolutionBookFormState state;
  final ResolutionBookFormBloc bloc;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AppCard(
      title: loc.rbFormMeetingInfo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldGrid(children: [..._when(loc), _type(loc), _chair(context, loc), _status(loc)]),
          const SizedBox(height: 12),
          DatePickerField(
            label: loc.rbFormNextMeeting,
            value: state.nextMeetingDate,
            icon: Icons.event_repeat_outlined,
            onPicked: (v) => bloc.add(ResolutionBookFormChanged(nextMeetingDate: v)),
          ),
        ],
      ),
    );
  }

  List<Widget> _when(AppLocalizations loc) => [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The number is fixed once the meeting exists.
            if (state.isEdit)
              InputDecorator(
                decoration: InputDecoration(labelText: loc.rbFormMeetingNo, prefixIcon: const Icon(Icons.tag)),
                child: Text(state.meetingNo),
              )
            else
              SyncedTextField(
                label: loc.rbFormMeetingNo,
                value: state.meetingNo,
                icon: Icons.tag,
                onChanged: (v) => bloc.add(ResolutionBookFormChanged(meetingNo: v)),
              ),
            if (state.isMeetingNoSuggested && state.meetingNo.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 4), child: Text(loc.rbFormAutoNo)),
          ],
        ),
        DatePickerField(
          label: loc.rbFormDate,
          value: state.date,
          onPicked: (v) => bloc.add(ResolutionBookFormChanged(date: v)),
        ),
        TimePickerField(
          label: loc.rbFormTime,
          value: state.time,
          onPicked: (v) => bloc.add(ResolutionBookFormChanged(time: v)),
        ),
      ];

  Widget _type(AppLocalizations loc) => DropdownButtonFormField<MeetingType>(
        initialValue: state.meetingType,
        isExpanded: true,
        decoration: InputDecoration(labelText: loc.rbFormType, prefixIcon: const Icon(Icons.videocam_outlined)),
        items: [
          DropdownMenuItem(value: MeetingType.online, child: Text(loc.rbTypeOnline)),
          DropdownMenuItem(value: MeetingType.offline, child: Text(loc.rbTypeOffline)),
        ],
        onChanged: (v) => bloc.add(ResolutionBookFormChanged(meetingType: v)),
      );

  /// Picked from the members, or typed when their list may not be read.
  Widget _chair(BuildContext context, AppLocalizations loc) {
    if (state.members.isEmpty) {
      return SyncedTextField(
        key: const Key('chairName'),
        label: loc.rbFormChairperson,
        value: state.chairperson,
        icon: Icons.person_outline,
        keyboardType: TextInputType.name,
        onChanged: (v) => bloc.add(ResolutionBookFormChanged(chairperson: v, chairpersonId: '')),
      );
    }
    return MemberPickerField(
      key: const Key('chairPicker'),
      label: loc.rbFormChairperson,
      hint: loc.rbFormChairpersonPlaceholder,
      value: state.chairperson,
      onTap: () async {
        final picked = await showMemberPicker(context, title: loc.rbFormChairperson, members: state.members);
        if (picked == null || picked.isEmpty) return;
        bloc.add(ResolutionBookFormChanged(chairperson: picked.first.fullName, chairpersonId: picked.first.id));
      },
    );
  }

  Widget _status(AppLocalizations loc) => DropdownButtonFormField<MeetingStatus>(
        initialValue: state.status_ == MeetingStatus.unknown ? null : state.status_,
        isExpanded: true,
        decoration: InputDecoration(labelText: loc.rbFormStatus, prefixIcon: const Icon(Icons.flag_outlined)),
        items: [
          DropdownMenuItem(value: MeetingStatus.completed, child: Text(loc.rbStatusCompleted)),
          DropdownMenuItem(value: MeetingStatus.scheduled, child: Text(loc.rbStatusScheduled)),
          DropdownMenuItem(value: MeetingStatus.cancelled, child: Text(loc.rbStatusCancelled)),
        ],
        onChanged: (v) => bloc.add(ResolutionBookFormChanged(status: v)),
      );
}

/// Which body sits, its formal start, and the quorum acknowledgement.
class MeetingSittingFields extends StatelessWidget {
  const MeetingSittingFields({super.key, required this.state, required this.bloc});

  final ResolutionBookFormState state;
  final ResolutionBookFormBloc bloc;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final locked = state.isNoticePublished;
    final hint = switch (state.councilType) {
      CouncilType.agm => loc.rbFormNoticeAgm,
      CouncilType.emergency => loc.rbFormNoticeEmergency,
      _ => null,
    };
    return AppCard(
      title: loc.rbFormCouncilType,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InputDecorator(
            decoration: InputDecoration(helperText: locked ? null : hint, helperMaxLines: 3),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<CouncilType>(
                key: const Key('councilType'),
                value: state.councilType,
                isExpanded: true,
                isDense: true,
                items: [
                  for (final t in CouncilType.values)
                    DropdownMenuItem(value: t, child: Text(councilTypeLabel(t, loc))),
                ],
                onChanged: locked ? null : (v) => bloc.add(ResolutionBookFormChanged(councilType: v)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(loc.rbFormScheduledStart, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          IgnorePointer(
            ignoring: locked,
            child: FieldGrid(
              children: [
                DatePickerField(
                  label: loc.rbFormDate,
                  value: state.scheduledDate,
                  onPicked: (v) => bloc.add(ResolutionBookFormChanged(scheduledDate: v)),
                ),
                TimePickerField(
                  label: loc.rbFormTime,
                  value: state.scheduledTime,
                  onPicked: (v) => bloc.add(ResolutionBookFormChanged(scheduledTime: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            locked ? loc.rbFormNoticeLocked : loc.rbFormScheduledStartHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (state.needsQuorumAcknowledgement) ...[
            const SizedBox(height: 12),
            NoticeBanner(
              tone: NoticeTone.warning,
              message: state.isBelowQuorum ? loc.rbFormQuorumShortfall : loc.rbFormQuorumRejected,
            ),
            CheckboxListTile(
              key: const Key('formAcknowledgeNoQuorum'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(loc.rbFormAcknowledgeNoQuorum),
              value: state.acknowledgeNoQuorum,
              onChanged: (v) => bloc.add(ResolutionBookFormChanged(acknowledgeNoQuorum: v)),
            ),
          ],
        ],
      ),
    );
  }
}

class MeetingAgendaCard extends StatelessWidget {
  const MeetingAgendaCard({super.key, required this.state, required this.bloc});

  final ResolutionBookFormState state;
  final ResolutionBookFormBloc bloc;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AppCard(
      title: loc.rbFormAgendaSummary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SyncedTextField(
            key: const Key('meetingAgenda'),
            label: loc.rbFormAgenda,
            value: state.agenda,
            maxLines: 5,
            maxLength: _agendaMax,
            onChanged: (v) => bloc.add(ResolutionBookFormChanged(agenda: v)),
          ),
          const SizedBox(height: 12),
          SyncedTextField(
            label: loc.rbFormSummary,
            value: state.summary,
            maxLines: 6,
            maxLength: _summaryMax,
            onChanged: (v) => bloc.add(ResolutionBookFormChanged(summary: v)),
          ),
        ],
      ),
    );
  }
}

/// Who was invited, and who came.
class MeetingAttendanceEditor extends StatelessWidget {
  const MeetingAttendanceEditor({super.key, required this.state, required this.bloc});

  final ResolutionBookFormState state;
  final ResolutionBookFormBloc bloc;

  Future<void> _pick(BuildContext context, AppLocalizations loc) async {
    final picked = await showMemberPicker(
      context,
      title: loc.rbFormAttendance,
      members: state.members,
      selected: [for (final a in state.attendance) a.member],
      multiple: true,
    );
    if (picked != null) bloc.add(ResolutionBookFormAttendeesPicked(picked));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    String n(int v) => bnNumber(v, locale: loc.localeName);
    return AppCard(
      title: loc.rbFormAttendance,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            key: const Key('attendancePicker'),
            label: loc.rbFormAttendancePlaceholder,
            icon: Icons.group_add_outlined,
            variant: AppButtonVariant.secondary,
            onPressed: state.members.isEmpty ? null : () => _pick(context, loc),
          ),
          if (state.attendance.isNotEmpty)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(loc.rbFormPresentCount(n(state.presentCount), n(state.attendance.length))),
                TextButton(
                  onPressed: () => bloc.add(const ResolutionBookFormAttendanceMarked(AttendanceStatus.present)),
                  child: Text(loc.rbFormMarkAllPresent),
                ),
              ],
            ),
          for (final a in state.attendance)
            SwitchListTile(
              key: ValueKey('attendance_${a.member.id}'),
              contentPadding: EdgeInsets.zero,
              title: Text(a.member.fullName),
              subtitle: Text(
                  a.status == AttendanceStatus.present ? loc.rbAttendancePresent : loc.rbAttendanceAbsent),
              value: a.status == AttendanceStatus.present,
              onChanged: (present) => bloc.add(ResolutionBookFormAttendanceMarked(
                present ? AttendanceStatus.present : AttendanceStatus.absent,
                memberId: a.member.id,
              )),
            ),
        ],
      ),
    );
  }
}

/// Recordings and papers that go up right after the meeting is saved.
class MeetingFilesCard extends StatefulWidget {
  const MeetingFilesCard({super.key, required this.state, required this.bloc, required this.pickFile});

  final ResolutionBookFormState state;
  final ResolutionBookFormBloc bloc;
  final MeetingFilePicker pickFile;

  @override
  State<MeetingFilesCard> createState() => _MeetingFilesCardState();
}

class _MeetingFilesCardState extends State<MeetingFilesCard> {
  bool _tooLarge = false;

  List<MeetingFile> get _files => widget.state.files;

  Future<void> _add() async {
    final file = await widget.pickFile();
    if (file == null || !mounted) return;
    setState(() => _tooLarge = file.isTooLarge);
    if (!file.isTooLarge) widget.bloc.add(ResolutionBookFormFilesChanged([..._files, file]));
  }

  void _remove(MeetingFile file) => widget.bloc.add(ResolutionBookFormFilesChanged([
        for (final f in _files)
          if (!identical(f, file)) f,
      ]));

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AppCard(
      title: loc.rbFormAttachments,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(loc.rbFormDropzone),
          Text(loc.rbFormDropzoneHint, style: Theme.of(context).textTheme.bodySmall),
          for (final f in _files)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.attach_file),
              title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(formatFileSize(f.size, loc.localeName)),
              trailing: IconButton(
                tooltip: loc.rbFormRemoveFile,
                icon: const Icon(Icons.close),
                onPressed: () => _remove(f),
              ),
            ),
          if (_tooLarge) NoticeBanner(tone: NoticeTone.error, message: loc.rbFormFileTooLarge),
          const SizedBox(height: 8),
          AddItemButton(
            key: const Key('addMeetingFile'),
            label: loc.rbRecordingsUpload,
            icon: Icons.attach_file,
            onPressed: _add,
          ),
        ],
      ),
    );
  }
}
