import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/format/bn_format.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/validation/bd_input.dart' show toAsciiDigits;
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/download_utils.dart';
import '../../../shared/widgets/download_button.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/governance_repository.dart';
import '../domain/governance_entities.dart';
import '../presentation/governance_cubits.dart';
import '../presentation/governance_errors.dart';
import '../presentation/list_form_cubit.dart';
import 'governance_labels.dart';
import 'governance_widgets.dart';

/// Welfare fund: apply for help and follow the committee's decision.
class WelfareFundPage extends StatelessWidget {
  const WelfareFundPage({super.key, this.repository, this.openFile = saveAndOpenFile});

  final GovernanceRepository? repository;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = governanceRepo(repository);
    return BlocProvider(
      create: (_) => WelfareCubit(repo)..load(),
      child: GovPage<WelfareCubit, List<WelfareRequest>>(
        title: l10n.govWelfareTitle,
        subtitle: l10n.govWelfareSubtitle,
        icon: Icons.volunteer_activism_outlined,
        builder: (context, requests, state) => [
          _ApplyForm(state: state),
          SectionTitle(l10n.govWelfareMine),
          if (requests.isEmpty)
            EmptyState(message: l10n.govWelfareEmpty, icon: Icons.volunteer_activism_outlined)
          else
            for (final r in requests)
              _RequestCard(request: r, letter: () => repo.welfareLetter(r.id), openFile: openFile),
        ],
      ),
    );
  }
}

class _ApplyForm extends StatefulWidget {
  const _ApplyForm({required this.state});

  final ListFormState<List<WelfareRequest>> state;

  @override
  State<_ApplyForm> createState() => _ApplyFormState();
}

class _ApplyFormState extends State<_ApplyForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  String _type = 'medical';
  bool _mine = false;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  /// Accepts Bangla or English digits.
  num? _parseAmount(String text) => num.tryParse(toAsciiDigits(text.trim()).replaceAll(',', ''));

  String? _validateAmount(String? v) {
    final l10n = AppLocalizations.of(context);
    if ((v ?? '').trim().isEmpty) return l10n.govFieldRequired;
    final n = _parseAmount(v!);
    return n == null || n <= 0 ? l10n.govWelfareAmountInvalid : null;
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _mine = true);
    final ok = await context.read<WelfareCubit>().apply(
          requestType: _type,
          amount: _parseAmount(_amount.text)!,
          reason: _reason.text.trim(),
        );
    if (!ok || !mounted) return;
    _amount.clear();
    _reason.clear();
    showAppToast(context, AppLocalizations.of(context).govWelfareApplyDone);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GovCard(
      title: l10n.govWelfareApplyTitle,
      hint: l10n.govWelfareApplyHint,
      icon: Icons.edit_note_outlined,
      children: [
        Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l10n.govWelfareType, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            _TypePicker(selected: _type, onPicked: (t) => setState(() => _type = t)),
            const SizedBox(height: 16),
            GovField(
              key: const Key('welfareAmount'),
              controller: _amount,
              label: l10n.govWelfareAmount,
              keyboardType: TextInputType.number,
              validator: _validateAmount,
            ),
            GovField(
              key: const Key('welfareReason'),
              controller: _reason,
              label: l10n.govWelfareReason,
              lines: 4,
              maxLength: 5000,
            ),
            if (_mine) GovActionError(error: widget.state.actionError, action: GovAction.welfare),
            AppButton(
              key: const Key('welfareApply'),
              label: l10n.govWelfareApply,
              icon: Icons.send_outlined,
              expanded: true,
              loading: widget.state.busy,
              onPressed: _submit,
            ),
          ]),
        ),
      ],
    );
  }
}

/// Tap cards for the kind of help, two per row (Angular's type grid).
class _TypePicker extends StatelessWidget {
  const _TypePicker({required this.selected, required this.onPicked});

  static const _types = {
    'medical': Icons.medical_services_outlined,
    'emergency': Icons.warning_amber_outlined,
    'education': Icons.school_outlined,
    'other': Icons.auto_awesome_outlined,
  };

  final String selected;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final cards = [for (final e in _types.entries) Expanded(child: _card(context, e.key, e.value))];
    return Column(children: [
      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: cards.sublist(0, 2))),
      const SizedBox(height: 10),
      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: cards.sublist(2))),
    ]);
  }

  Widget _card(BuildContext context, String type, IconData icon) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final picked = type == selected;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      side: BorderSide(color: picked ? scheme.primary : scheme.outlineVariant, width: picked ? 2 : 1),
    );
    return Semantics(
      selected: picked,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: picked ? scheme.primaryContainer : scheme.surface,
        shape: shape,
        child: InkWell(
          key: Key('welfareType_$type'),
          customBorder: shape,
          onTap: () => onPicked(type),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, spacing: 6, children: [
              Icon(picked ? Icons.check_circle : icon, color: scheme.primary),
              Text(
                welfareTypeLabel(AppLocalizations.of(context), type),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge,
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.letter, required this.openFile});

  final WelfareRequest request;
  final Future<List<int>> Function() letter;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final r = request;
    final lang = govLang(context);
    final tone = switch (r.status) {
      'approved' || 'disbursed' => GovTone.good,
      'rejected' => GovTone.bad,
      'under_review' => GovTone.warn,
      _ => GovTone.neutral,
    };
    return AppCard(
      title: welfareTypeLabel(l10n, r.requestType),
      trailing: GovBadge(tone, welfareStatusLabel(l10n, r.status)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(r.requestNo, style: theme.textTheme.bodySmall),
        const SizedBox(height: 6),
        Text(l10n.govWelfareRequested(taka(r.amountRequested, locale: lang))),
        if (r.approvedAmount != null) Text(l10n.govWelfareApproved(taka(r.approvedAmount, locale: lang))),
        const SizedBox(height: 6),
        Text(r.reason),
        if (r.committeeReason != null && r.committeeReason!.isNotEmpty)
          DetailRow(label: l10n.govWelfareCommitteeReason, value: r.committeeReason!),
        if (r.isDecided)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: DownloadButton(
              label: l10n.welfareFundDecisionLetter,
              fetch: letter,
              fileName: '${r.requestNo}-decision.pdf',
              failedMessage: l10n.welfareFundLetterError,
              openFile: openFile,
            ),
          ),
      ]),
    );
  }
}
