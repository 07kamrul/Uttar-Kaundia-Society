import 'package:flutter/material.dart';

import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/domain/governance_entities.dart';
import '../../../governance/pages/amendment_widgets.dart' show ConstitutionVersionCard;
import '../../../governance/pages/governance_widgets.dart' show GovCard, GovField;
import '../../../member/presentation/widgets/member_ui.dart' show Gutter;
import '../bloc/amendments_admin_cubit.dart';
import 'management_widgets.dart' show confirmDialog;
import 'membership_governance_widgets.dart' show GovernanceError;

const int _fullTextLimit = 500000;

/// The version register, or the form for its very first version. [versions] is
/// null when the register could not be read.
class ConstitutionVersionsSection extends StatelessWidget {
  const ConstitutionVersionsSection({super.key, required this.versions, required this.cubit});

  final List<ConstitutionVersion>? versions;
  final AmendmentsAdminCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final known = versions;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(l.amendmentsVersionsTitle),
      Gutter(child: Text(l.amendmentsVersionsAdminHint, style: Theme.of(context).textTheme.bodySmall)),
      if (known == null)
        InlineError(message: l.amendmentsLoadError, onRetry: cubit.load)
      else if (known.isEmpty)
        _SeedForm(cubit: cubit)
      else
        for (final v in known) ConstitutionVersionCard(key: ValueKey(v.id), version: v),
    ]);
  }
}

class _SeedForm extends StatefulWidget {
  const _SeedForm({required this.cubit});

  final AmendmentsAdminCubit cubit;

  @override
  State<_SeedForm> createState() => _SeedFormState();
}

class _SeedFormState extends State<_SeedForm> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final l = AppLocalizations.of(context);
    final yes = await confirmDialog(
      context,
      title: l.amendmentsSeed,
      message: l.amendmentsVersionsAdminHint,
      confirmLabel: l.amendmentsSeed,
    );
    if (yes && mounted) await widget.cubit.seed(_text.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cubit = widget.cubit;
    final error = cubit.errorOf(AmendmentsAdminCubit.seedRow);
    return GovCard(
      title: l.amendmentsSeed,
      hint: l.amendmentsSeedHint,
      icon: Icons.history_edu_outlined,
      children: [
        Form(
          key: _form,
          child: GovField(
            key: const Key('seedText'),
            controller: _text,
            label: l.amendmentsSeedText,
            lines: 6,
            maxLength: _fullTextLimit,
          ),
        ),
        if (error != null) GovernanceError(apiErrorMessage(l, error)),
        AppButton(
          key: const Key('seedSubmit'),
          label: l.amendmentsSeed,
          icon: Icons.add,
          loading: cubit.isSaving(AmendmentsAdminCubit.seedRow),
          onPressed: cubit.isLocked ? null : _submit,
        ),
      ],
    );
  }
}
