import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/validation/bd_input.dart' show toAsciiDigits;
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../bloc/resolution_book_form_bloc.dart';
import 'meeting_vote_controls.dart';
import 'member_picker.dart';
import 'member_ui.dart';

const _decisionMax = 2000;

/// The decisions of a new meeting with their votes and follow-up.
class MeetingResolutionsEditor extends StatelessWidget {
  const MeetingResolutionsEditor({super.key, required this.state, required this.bloc});

  final ResolutionBookFormState state;
  final ResolutionBookFormBloc bloc;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AppCard(
      title: loc.rbFormResolutions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.votesExceedPresent)
            NoticeBanner(
              tone: NoticeTone.warning,
              message: loc.rbFormVotesExceedInline(bnNumber(state.presentCount, locale: loc.localeName)),
            ),
          for (var i = 0; i < state.resolutions.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _ResolutionEditor(index: i, state: state, bloc: bloc),
          ],
          AddItemButton(
            label: loc.rbFormAddResolution,
            onPressed: () => bloc.add(const ResolutionBookFormResolutionAdded()),
          ),
        ],
      ),
    );
  }
}

class _ResolutionEditor extends StatelessWidget {
  const _ResolutionEditor({required this.index, required this.state, required this.bloc});

  final int index;
  final ResolutionBookFormState state;
  final ResolutionBookFormBloc bloc;

  void _update(FormResolutionRow row) => bloc.add(ResolutionBookFormResolutionChanged(index, row));

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final row = state.resolutions[index];
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh.withValues(alpha: 0.5),
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  loc.rbDetailResolutionNo(bnNumber(index + 1, locale: loc.localeName)),
                  style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                ),
              ),
              IconButton(
                tooltip: loc.rbFormRemoveResolution,
                icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                onPressed: () => bloc.add(ResolutionBookFormResolutionRemoved(index)),
              ),
            ],
          ),
          SyncedTextField(
            label: loc.rbFormDecision,
            value: row.decision,
            maxLines: 3,
            maxLength: _decisionMax,
            errorText: state.submitAttempted && row.decision.trim().isEmpty
                ? loc.rbFormIncomplete
                : null,
            onChanged: (v) => _update(row.copyWith(decision: v)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _VoteField(
                  label: loc.rbVoteFor,
                  value: row.voteFor,
                  onChanged: (v) => _update(row.copyWith(voteFor: v)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _VoteField(
                  label: loc.rbVoteAgainst,
                  value: row.voteAgainst,
                  onChanged: (v) => _update(row.copyWith(voteAgainst: v)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _VoteField(
                  label: loc.rbVoteNeutral,
                  value: row.voteNeutral,
                  onChanged: (v) => _update(row.copyWith(voteNeutral: v)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          VoteModeField(value: row.voteMode, onChanged: (v) => _update(row.copyWith(voteMode: () => v))),
          if (row.isTied) ...[
            const SizedBox(height: 12),
            CastingVoteField(
              value: row.castingVote,
              hint: loc.rbFormCastingVoteHint,
              onChanged: (v) => _update(row.copyWith(castingVote: () => v)),
            ),
            const SizedBox(height: 12),
            SyncedTextField(
              label: loc.rbFormCastingNote,
              value: row.castingNote,
              onChanged: (v) => _update(row.copyWith(castingNote: v)),
            ),
          ],
          const SizedBox(height: 12),
          FieldGrid(
            children: [
              if (state.members.isNotEmpty) _assignee(context, loc, row),
              DatePickerField(
                label: loc.rbFormDueDate,
                value: row.dueDate,
                onPicked: (v) => _update(row.copyWith(dueDate: v)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SyncedTextField(
            label: loc.rbFormTask,
            value: row.task,
            icon: Icons.task_alt,
            textInputAction: TextInputAction.done,
            onChanged: (v) => _update(row.copyWith(task: v)),
          ),
        ],
      ),
    );
  }

  Widget _assignee(BuildContext context, AppLocalizations loc, FormResolutionRow row) => MemberPickerField(
        label: loc.rbFormAssignee,
        hint: loc.rbFormAssigneePlaceholder,
        value: row.assignee?.fullName ?? '',
        onCleared: () => _update(row.copyWith(assignee: () => null)),
        onTap: () async {
          final picked = await showMemberPicker(context, title: loc.rbFormAssignee, members: state.members);
          if (picked != null && picked.isNotEmpty) _update(row.copyWith(assignee: () => picked.first));
        },
      );
}

/// Numeric vote input. Re-syncs from state only when the parsed number
/// differs, so clearing the field to retype doesn't snap back to "0".
class _VoteField extends StatefulWidget {
  const _VoteField({required this.label, required this.value, required this.onChanged});

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_VoteField> createState() => _VoteFieldState();
}

class _VoteFieldState extends State<_VoteField> {
  static int _count(String text) => int.tryParse(toAsciiDigits(text)) ?? 0;

  late final TextEditingController _controller = TextEditingController(text: '${widget.value}');

  @override
  void didUpdateWidget(covariant _VoteField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_count(_controller.text) != widget.value) {
      _controller.text = '${widget.value}';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      textAlign: TextAlign.center,
      // Bangla digits count too.
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9০-৯]'))],
      decoration: InputDecoration(
        labelText: widget.label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      ),
      onChanged: (v) => widget.onChanged(_count(v)),
    );
  }
}
