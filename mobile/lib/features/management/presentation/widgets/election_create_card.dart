import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/domain/election_admin_entities.dart';
import '../../../governance/domain/governance_entities.dart';
import '../../../governance/pages/governance_widgets.dart' show GovCard, GovField;
import '../../../governance/presentation/list_form_cubit.dart';
import '../../../registers/pages/register_widgets.dart' show RegDateField;
import '../bloc/elections_admin_cubits.dart';
import 'membership_governance_widgets.dart' show GovernanceError;

const int _titleLimit = 255;

/// A new election: a title and the two windows. Stays filled in until saved.
class ElectionCreateCard extends StatefulWidget {
  const ElectionCreateCard({super.key, required this.onCreate, required this.onClose});

  final Future<bool> Function(ElectionDraft draft) onCreate;
  final VoidCallback onClose;

  @override
  State<ElectionCreateCard> createState() => _ElectionCreateCardState();
}

class _ElectionCreateCardState extends State<ElectionCreateCard> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  ElectionDraft _dates =
      const ElectionDraft(title: '', nominationStart: '', nominationEnd: '', votingStart: '', votingEnd: '');
  bool _isOrderWrong = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _setDates({String? nominationStart, String? nominationEnd, String? votingStart, String? votingEnd}) =>
      setState(() {
        _isOrderWrong = false;
        _dates = ElectionDraft(
          title: '',
          nominationStart: nominationStart ?? _dates.nominationStart,
          nominationEnd: nominationEnd ?? _dates.nominationEnd,
          votingStart: votingStart ?? _dates.votingStart,
          votingEnd: votingEnd ?? _dates.votingEnd,
        );
      });

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    if (!_dates.isInOrder) return setState(() => _isOrderWrong = true);
    await widget.onCreate(ElectionDraft(
      title: _title.text.trim(),
      nominationStart: _dates.nominationStart,
      nominationEnd: _dates.nominationEnd,
      votingStart: _dates.votingStart,
      votingEnd: _dates.votingEnd,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GovCard(
      title: l.electionsAdminCreateTitle,
      hint: l.electionsAdminCreateSub,
      icon: Icons.add_circle_outline,
      children: [
        Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            GovField(
              key: const Key('electionTitle'),
              controller: _title,
              label: l.electionsAdminElectionTitle,
              maxLength: _titleLimit,
            ),
            _date('NominationStart', l.electionsWindowsNominationStart, _dates.nominationStart,
                (v) => _setDates(nominationStart: v)),
            _date('NominationEnd', l.electionsWindowsNominationEnd, _dates.nominationEnd,
                (v) => _setDates(nominationEnd: v)),
            _date('VotingStart', l.electionsWindowsVotingStart, _dates.votingStart,
                (v) => _setDates(votingStart: v)),
            _date('VotingEnd', l.electionsWindowsVotingEnd, _dates.votingEnd, (v) => _setDates(votingEnd: v)),
            if (_isOrderWrong)
              KeyedSubtree(
                key: const Key('electionOrderError'),
                child: GovernanceError(l.electionsAdminWindowOrderHint),
              )
            else
              Text(l.electionsAdminWindowOrderHint, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            BlocBuilder<ElectionsListCubit, ListFormState<List<Election>>>(
              builder: (context, state) => _actions(l, state),
            ),
          ]),
        ),
      ],
    );
  }

  Widget _date(String key, String label, String value, ValueChanged<String> onChanged) =>
      RegDateField(key: Key('election$key'), label: label, value: value, onChanged: onChanged);

  Widget _actions(AppLocalizations l, ListFormState<List<Election>> state) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (state.actionError != null) ...[
          GovernanceError(apiErrorMessage(l, state.actionError!)),
          const SizedBox(height: 8),
        ],
        Wrap(spacing: 8, runSpacing: 8, children: [
          AppButton(
            key: const Key('electionCreate'),
            label: l.electionsAdminCreate,
            icon: Icons.add,
            loading: state.busy,
            onPressed: state.loading ? null : _submit,
          ),
          TextButton(
            key: const Key('electionCreateClose'),
            onPressed: state.busy ? null : widget.onClose,
            child: Text(l.commonClose),
          ),
        ]),
      ]);
}
