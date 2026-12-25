import 'package:flutter/material.dart';

import '../../../../core/validation/bd_input.dart' show toAsciiDigits;
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_widgets.dart' show GovField;
import '../../../member/presentation/widgets/member_ui.dart' show NoticeBanner, NoticeTone;
import '../../data/amendments_admin_repository.dart';

const double _maxWidth = 480;

/// A count of votes in Bangla or English digits; null when it is not one.
int? _count(String? text) {
  final value = int.tryParse(toAsciiDigits((text ?? '').trim()));
  return value != null && value >= 0 ? value : null;
}

/// Asks for the counted votes. [majorityHint] says what is needed. [onSubmit]
/// returns the message to show, or null when the votes were saved; until then
/// the dialog keeps the numbers.
Future<void> showVoteTallyDialog(
  BuildContext context, {
  required String majorityHint,
  required Future<String?> Function(VoteTally votes) onSubmit,
}) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _VoteTallyDialog(majorityHint: majorityHint, onSubmit: onSubmit),
    );

class _VoteTallyDialog extends StatefulWidget {
  const _VoteTallyDialog({required this.majorityHint, required this.onSubmit});

  final String majorityHint;
  final Future<String?> Function(VoteTally votes) onSubmit;

  @override
  State<_VoteTallyDialog> createState() => _VoteTallyDialogState();
}

class _VoteTallyDialogState extends State<_VoteTallyDialog> {
  final _form = GlobalKey<FormState>();
  final _for = TextEditingController();
  final _against = TextEditingController();
  final _abstain = TextEditingController();
  bool _isSending = false;
  String? _failure;

  @override
  void dispose() {
    _for.dispose();
    _against.dispose();
    _abstain.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSending || !(_form.currentState?.validate() ?? false)) return;
    final votes = VoteTally(
      votesFor: _count(_for.text)!,
      against: _count(_against.text)!,
      abstain: _count(_abstain.text)!,
    );
    // Nobody voted: the server refuses that, and so no majority is possible.
    if (votes.total == 0) return setState(() => _failure = widget.majorityHint);
    setState(() {
      _isSending = true;
      _failure = null;
    });
    final failure = await widget.onSubmit(votes);
    if (!mounted) return;
    if (failure == null) return Navigator.of(context).pop();
    setState(() {
      _isSending = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return PopScope(
      canPop: !_isSending,
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.amendmentsRecordVotes, style: text.titleLarge),
                  const SizedBox(height: 8),
                  Text(widget.majorityHint, style: text.bodyMedium),
                  const SizedBox(height: 8),
                  Text(l.amendmentsDecideWarning, style: text.bodyMedium),
                  const SizedBox(height: 16),
                  AbsorbPointer(absorbing: _isSending, child: _fields(l)),
                  if (_failure != null)
                    Semantics(
                      key: const Key('votesFailure'),
                      liveRegion: true,
                      child: NoticeBanner(tone: NoticeTone.error, message: _failure!, margin: EdgeInsets.zero),
                    ),
                  const SizedBox(height: 8),
                  _actions(l),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fields(AppLocalizations l) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (key, controller, label) in [
          ('votesFor', _for, l.amendmentsVotesFor),
          ('votesAgainst', _against, l.amendmentsVotesAgainst),
          ('votesAbstain', _abstain, l.amendmentsVotesAbstain),
        ])
          GovField(
            key: Key(key),
            controller: controller,
            label: label,
            keyboardType: TextInputType.number,
            maxLength: 6,
            validator: (v) => _count(v) == null ? l.govFieldRequired : null,
          ),
      ]);

  Widget _actions(AppLocalizations l) => Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
        TextButton(
          onPressed: _isSending ? null : () => Navigator.of(context).pop(),
          child: Text(l.commonCancel),
        ),
        AppButton(
          key: const Key('votesSubmit'),
          label: l.amendmentsDecide,
          loading: _isSending,
          onPressed: _submit,
        ),
      ]);
}
