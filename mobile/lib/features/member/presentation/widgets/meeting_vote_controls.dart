import 'package:flutter/material.dart';

import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../management/presentation/widgets/management_widgets.dart' show confirmDialog;
import '../../domain/resolution_book_entities.dart';

/// What the vote controls of a meeting may do.
class MeetingVoteActions {
  const MeetingVoteActions({
    required this.canEdit,
    required this.errors,
    required this.onMode,
    required this.onCastingVote,
  });

  /// False shows the current values without letting them change.
  final bool canEdit;

  /// Refused changes, by resolution id.
  final Map<String, Object> errors;
  final void Function(Resolution resolution, VoteMode? mode) onMode;
  final void Function(Resolution resolution, VoteChoice? vote) onCastingVote;
}

/// Vote mode, and on a tie the chair's casting vote.
class MeetingVoteControls extends StatelessWidget {
  const MeetingVoteControls({super.key, required this.resolution, required this.saving, required this.actions});

  final Resolution resolution;
  final bool saving;
  final MeetingVoteActions actions;

  /// Going secret deletes who voted for what, so that is confirmed first.
  Future<void> _changeMode(BuildContext context, VoteMode? mode) async {
    if (mode == resolution.voteMode) return;
    if (mode == VoteMode.secret && resolution.openChoices.isNotEmpty) {
      final loc = AppLocalizations.of(context);
      final ok = await confirmDialog(
        context,
        title: loc.rbVoteModeSecret,
        message: loc.rbDetailSecretWarning,
        destructive: true,
      );
      if (!ok) return;
    }
    actions.onMode(resolution, mode);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final r = resolution;
    final enabled = actions.canEdit && !saving;
    final error = actions.errors[r.id];
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VoteModeField(
            fieldKey: Key('voteMode_${r.id}'),
            value: r.voteMode,
            onChanged: enabled ? (mode) => _changeMode(context, mode) : null,
          ),
          if (r.isTied) ...[
            const SizedBox(height: 12),
            CastingVoteField(
              fieldKey: Key('castingVote_${r.id}'),
              value: r.castingVote,
              onChanged: enabled ? (vote) => actions.onCastingVote(r, vote) : null,
            ),
            if (r.castingVote != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(loc.rbDetailCastingVoteRecorded, style: Theme.of(context).textTheme.bodySmall),
              ),
          ],
          if ((r.castingNote ?? '').isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 6), child: Text(r.castingNote!)),
          if (error != null)
            MeetingActionError(apiErrorMessage(loc, error), key: Key('resolutionError_${r.id}')),
        ],
      ),
    );
  }
}

class VoteModeField extends StatelessWidget {
  const VoteModeField({super.key, this.fieldKey, required this.value, required this.onChanged});

  final Key? fieldKey;
  final VoteMode? value;
  final ValueChanged<VoteMode?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return _ChoiceField<VoteMode>(
      fieldKey: fieldKey,
      label: loc.rbFormVoteMode,
      value: value,
      options: [
        (null, loc.rbVoteModePlain),
        (VoteMode.open, loc.rbVoteModeOpen),
        (VoteMode.secret, loc.rbVoteModeSecret),
      ],
      onChanged: onChanged,
    );
  }
}

class CastingVoteField extends StatelessWidget {
  const CastingVoteField({super.key, this.fieldKey, required this.value, required this.onChanged, this.hint});

  final Key? fieldKey;
  final VoteChoice? value;
  final ValueChanged<VoteChoice?>? onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return _ChoiceField<VoteChoice>(
      fieldKey: fieldKey,
      label: loc.rbFormCastingVote,
      hint: hint,
      value: value,
      options: [
        (null, loc.rbCastingVoteNone),
        (VoteChoice.inFavour, loc.rbCastingVoteFor),
        (VoteChoice.against, loc.rbCastingVoteAgainst),
        (VoteChoice.neutral, loc.rbCastingVoteNeutral),
      ],
      onChanged: onChanged,
    );
  }
}

/// A dropdown that always shows the stored value: a refused change does not
/// stay on screen.
class _ChoiceField<T extends Object> extends StatelessWidget {
  const _ChoiceField({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
  });

  final Key? fieldKey;
  final String label;
  final String? hint;
  final T? value;
  final List<(T?, String)> options;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) => InputDecorator(
        decoration: InputDecoration(labelText: label, helperText: hint, helperMaxLines: 3),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T?>(
            key: fieldKey,
            value: value,
            isExpanded: true,
            isDense: true,
            items: [for (final (v, text) in options) DropdownMenuItem<T?>(value: v, child: Text(text))],
            onChanged: onChanged,
          ),
        ),
      );
}

/// Who voted for what, on an open vote.
class OpenChoicesList extends StatelessWidget {
  const OpenChoicesList({super.key, required this.choices});

  final List<OpenChoice> choices;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(loc.rbDetailOpenChoices, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final c in choices)
                StatusBadge(
                  label: '${c.member.fullName}: ${_label(loc, c.choice)}',
                  kind: switch (c.choice) {
                    VoteChoice.inFavour => StatusKind.approved,
                    VoteChoice.against => StatusKind.rejected,
                    VoteChoice.neutral => StatusKind.neutral,
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _label(AppLocalizations loc, VoteChoice choice) => switch (choice) {
        VoteChoice.inFavour => loc.rbChoiceFor,
        VoteChoice.against => loc.rbChoiceAgainst,
        VoteChoice.neutral => loc.rbChoiceNeutral,
      };
}

/// One refused action, next to its button and read out by screen readers.
class MeetingActionError extends StatelessWidget {
  const MeetingActionError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Semantics(
          liveRegion: true,
          child: Text(message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
      );
}
