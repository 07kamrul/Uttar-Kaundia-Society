import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../../registers/domain/fund_controls_entities.dart' show IncomeSource;
import '../finance_texts.dart';
import 'code_point_limit_formatter.dart';
import 'management_widgets.dart';

const _justificationMaxLength = 2000;
const _govRefMaxLength = 128;

/// Where an income came from, and the approval foreign money needs.
class FinanceIncomePolicy extends StatelessWidget {
  const FinanceIncomePolicy({
    super.key,
    required this.sources,
    required this.source,
    required this.onSourceChanged,
    required this.isForeign,
    required this.onForeignChanged,
    required this.justification,
    required this.govRef,
  });

  final List<IncomeSource> sources;
  final String? source;
  final ValueChanged<String?> onSourceChanged;
  final bool isForeign;
  final ValueChanged<bool> onForeignChanged;
  final TextEditingController justification;
  final TextEditingController govRef;

  bool get _needsReason => sources.any((s) => s.key == source && s.requiresJustification);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SectionHeading(l10n.adminFinanceManagementFormSectionIncome),
        _sourceField(context, l10n),
        if (_needsReason)
          TextFormField(
            key: const Key('financeJustification'),
            controller: justification,
            minLines: 2,
            maxLines: 4,
            inputFormatters: const [CodePointLimitFormatter(_justificationMaxLength)],
            decoration: InputDecoration(labelText: l10n.adminFinanceManagementIncomeSourceJustification),
            validator: (text) => (text ?? '').trim().isEmpty
                ? l10n.adminFinanceManagementErrorsJustificationRequired
                : null,
          ),
        SwitchListTile(
          key: const Key('financeForeign'),
          contentPadding: EdgeInsets.zero,
          value: isForeign,
          title: Text(l10n.adminFinanceManagementIncomeSourceForeign),
          onChanged: onForeignChanged,
        ),
        if (isForeign)
          TextFormField(
            key: const Key('financeGovRef'),
            controller: govRef,
            inputFormatters: const [CodePointLimitFormatter(_govRefMaxLength)],
            decoration: InputDecoration(labelText: l10n.adminFinanceManagementIncomeSourceGovRef),
            validator: (text) =>
                (text ?? '').trim().isEmpty ? l10n.adminFinanceManagementErrorsGovRefRequired : null,
          ),
      ],
    );
  }

  Widget _sourceField(BuildContext context, AppLocalizations l10n) {
    final current = source;
    final lang = govLang(context);
    final isListed = current == null || sources.any((s) => s.key == current);
    return DropdownButtonFormField<String?>(
      key: const Key('financeIncomeSource'),
      initialValue: current,
      isExpanded: true,
      decoration: InputDecoration(labelText: l10n.adminFinanceManagementIncomeSourceLabel),
      items: [
        DropdownMenuItem(child: Text(l10n.adminFinanceManagementIncomeSourceUnspecified)),
        for (final s in sources)
          DropdownMenuItem(
            value: s.key,
            child: Text(incomeSourceLabel(sources, s.key, lang), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        if (!isListed) DropdownMenuItem(value: current, child: const Text('—')),
      ],
      onChanged: onSourceChanged,
    );
  }
}
