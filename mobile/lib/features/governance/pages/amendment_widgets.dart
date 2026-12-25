import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../member/presentation/widgets/member_ui.dart' show NoticeBanner;
import '../domain/governance_entities.dart';
import 'governance_labels.dart';
import 'governance_widgets.dart';

/// Longest texts the server accepts.
const int _titleLimit = 255;
const int _rationaleLimit = 10000;
const int _textLimit = 100000;

typedef AmendmentSubmit = Future<bool> Function({
  required String title,
  required String rationale,
  required String proposedText,
  required bool isDissolution,
});

/// A proposal to amend the constitution, for members and for the committee.
/// Everything stays typed until [onSubmit] says it was saved.
class AmendmentProposeForm extends StatefulWidget {
  const AmendmentProposeForm({
    super.key,
    required this.title,
    required this.isBusy,
    required this.onSubmit,
    this.hint,
    this.error,
    this.onClose,
  });

  final String title;
  final String? hint;
  final bool isBusy;
  final AmendmentSubmit onSubmit;

  /// Shown above the button.
  final Widget? error;

  /// Adds a close button when given.
  final VoidCallback? onClose;

  @override
  State<AmendmentProposeForm> createState() => _AmendmentProposeFormState();
}

class _AmendmentProposeFormState extends State<AmendmentProposeForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _why = TextEditingController();
  final _text = TextEditingController();
  bool _isDissolution = false;

  @override
  void dispose() {
    _title.dispose();
    _why.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final ok = await widget.onSubmit(
      title: _title.text.trim(),
      rationale: _why.text.trim(),
      proposedText: _text.text,
      isDissolution: _isDissolution,
    );
    if (!ok || !mounted) return;
    _title.clear();
    _why.clear();
    _text.clear();
    setState(() => _isDissolution = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GovCard(
      title: widget.title,
      hint: widget.hint,
      icon: Icons.edit_note_outlined,
      children: [
        Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            GovField(
              key: const Key('amendTitle'),
              controller: _title,
              label: l.govAmendTitleField,
              maxLength: _titleLimit,
            ),
            GovField(
              key: const Key('amendRationale'),
              controller: _why,
              label: l.govAmendRationale,
              lines: 3,
              maxLength: _rationaleLimit,
            ),
            GovField(
              key: const Key('amendText'),
              controller: _text,
              label: l.govAmendText,
              lines: 5,
              maxLength: _textLimit,
            ),
            AppCheckbox(
              key: const Key('amendDissolution'),
              label: l.govAmendDissolution,
              value: _isDissolution,
              onChanged: (v) => setState(() => _isDissolution = v),
            ),
            if (_isDissolution) NoticeBanner(message: l.govAmendDissolutionNotice, margin: EdgeInsets.zero),
            if (widget.error != null) widget.error!,
            const SizedBox(height: 8),
            AppButton(
              key: const Key('amendSubmit'),
              label: l.govAmendSubmit,
              icon: Icons.send_outlined,
              expanded: true,
              loading: widget.isBusy,
              onPressed: _submit,
            ),
            if (widget.onClose != null)
              TextButton(
                key: const Key('amendClose'),
                onPressed: widget.isBusy ? null : widget.onClose,
                child: Text(l.commonClose),
              ),
          ]),
        ),
      ],
    );
  }
}

/// Status, majority and dissolution of a proposal.
class AmendmentBadges extends StatelessWidget {
  const AmendmentBadges(this.proposal, {super.key});

  final AmendmentProposal proposal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = proposal;
    final tone = switch (p.status) {
      'adopted' => GovTone.good,
      'rejected' => GovTone.bad,
      'scheduled' || 'withdrawn' => GovTone.warn,
      _ => GovTone.neutral,
    };
    return Wrap(spacing: 8, runSpacing: 6, children: [
      GovBadge(tone, amendStatusLabel(l, p.status)),
      GovBadge(GovTone.neutral, amendMajorityLabel(l, p.requiredMajority)),
      if (p.isDissolution) GovBadge(GovTone.bad, l.govAmendDissolutionTag),
      if (p.adoptedVersionNo != null)
        GovBadge(GovTone.good, l.govAmendAdoptedAs(govNumber(context, p.adoptedVersionNo!))),
    ]);
  }
}

/// One version of the constitution; its text opens on demand.
class ConstitutionVersionCard extends StatefulWidget {
  const ConstitutionVersionCard({super.key, required this.version});

  final ConstitutionVersion version;

  @override
  State<ConstitutionVersionCard> createState() => _ConstitutionVersionCardState();
}

class _ConstitutionVersionCardState extends State<ConstitutionVersionCard> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final v = widget.version;
    return AppCard(
      title: l.govAmendVersionLabel(govNumber(context, v.versionNo)),
      trailing: v.isCurrent ? GovBadge(GovTone.good, l.govAmendCurrent) : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (v.changesSummary != null && v.changesSummary!.isNotEmpty) Text(v.changesSummary!),
        TextButton(
          onPressed: () => setState(() => _isOpen = !_isOpen),
          child: Text(l.govAmendViewText),
        ),
        if (_isOpen) Text(v.fullText),
      ]),
    );
  }
}
