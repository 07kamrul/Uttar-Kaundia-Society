import 'package:flutter/material.dart';

import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../domain/fee_type_draft.dart';
import '../../domain/fee_type_entities.dart';
import '../../domain/finance_rules.dart';
import '../bloc/fee_catalog_cubit.dart';
import '../fee_type_texts.dart';
import 'date_filter_field.dart';
import 'fee_amount_field.dart';
import 'management_page_kit.dart';
import 'management_widgets.dart';

/// Sets a new rate for a fee; the figures asked for depend on how the fee is
/// worked out.
class FeeVersionForm extends StatefulWidget {
  const FeeVersionForm({
    super.key,
    required this.cubit,
    required this.fees,
    required this.isBusy,
    required this.today,
    this.initialKey,
  });

  final FeeCatalogCubit cubit;

  /// Active fees.
  final List<AdminFeeType> fees;
  final bool isBusy;

  /// `yyyy-MM-dd`.
  final String today;
  final String? initialKey;

  @override
  State<FeeVersionForm> createState() => _FeeVersionFormState();
}

class _FeeVersionFormState extends State<FeeVersionForm> {
  final _figures = {for (final part in FeeRatePart.values) part: TextEditingController()};
  late String? _key = widget.initialKey;
  FeeUnit? _pickedUnit;
  String _startDate = '';
  Object? _error;

  AdminFeeType? get _fee => widget.fees.where((fee) => fee.key == _key).firstOrNull;

  @override
  void dispose() {
    for (final controller in _figures.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _choose(String? key) => setState(() {
        _key = key;
        _pickedUnit = null;
        _error = null;
        for (final controller in _figures.values) {
          controller.clear();
        }
      });

  /// Null while a figure is missing or cannot be read.
  FeeRateInput? _rate(AdminFeeType fee) {
    final parts = <FeeRatePart, num>{};
    for (final part in fee.calculation.parts) {
      final text = _figures[part]?.text.trim() ?? '';
      if (text.isEmpty) continue;
      final value = parseFinanceAmount(text, allowZero: true);
      if (value == null) return null;
      parts[part] = value;
    }
    final rate = FeeRateInput(
      parts: parts,
      unit: _pickedUnit ?? fee.unit,
      startDate: _startDate.isEmpty ? null : _startDate,
    );
    return rate.isCompleteFor(fee.calculation) ? rate : null;
  }

  Future<void> _save(AdminFeeType fee, FeeRateInput rate) async {
    final l10n = AppLocalizations.of(context);
    final startsLater = _startDate.compareTo(widget.today) > 0;
    final summary = feeRateSummary(l10n, fee.calculation, rate.unit ?? fee.unit, rate.parts);
    final day = govDate(context, _startDate.isEmpty ? widget.today : _startDate);
    final isSure = await confirmDialog(
      context,
      title: l10n.adminFeeSettingsConfirmTitle,
      message: [
        feeTypeLabel(l10n, fee),
        l10n.adminFeeSettingsWizardSummaryNoOld(summary, day),
        if (!startsLater) l10n.adminFeeSettingsConfirmMessage,
      ].join('\n\n'),
      confirmLabel: l10n.adminFeeSettingsFormSubmit,
    );
    if (!isSure || !mounted) return;
    setState(() => _error = null);
    final isDone = await widget.cubit.addVersion(fee, rate);
    if (!mounted) return;
    if (!isDone) return setState(() => _error = widget.cubit.state.actionError);
    _choose(null);
    setState(() => _startDate = '');
    showAppToast(context, l10n.adminFeeSettingsVersionSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fee = _fee;
    final rate = fee == null ? null : _rate(fee);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          KeyedSubtree(
            key: const Key('feeVersionKey'),
            child: LabeledDropdown<String>(
              label: l10n.adminFeeSettingsFormKey,
              value: fee?.key,
              options: [for (final f in widget.fees) (f.key, feeTypeLabel(l10n, f))],
              onChanged: widget.isBusy ? null : _choose,
            ),
          ),
          if (fee != null) ...[
            Text('${fee.key} · ${feeCalculationLabel(l10n, fee.calculation)}'),
            for (final part in fee.calculation.parts)
              if (_figures[part] case final controller?)
                FeeAmountField(
                  key: Key('feePart_${part.apiField}'),
                  controller: controller,
                  label: feeRatePartLabel(l10n, part),
                  hint: feeRatePartHint(l10n, part),
                  onChanged: () => setState(() {}),
                ),
            _when(l10n, fee),
            if (_error case final error?)
              ManagementCallout(message: apiErrorMessage(l10n, error), icon: Icons.error_outline, error: true),
            AppButton(
              key: const Key('feeVersionSave'),
              label: l10n.adminFeeSettingsFormSubmit,
              icon: Icons.add_task_rounded,
              loading: widget.isBusy,
              onPressed: rate == null ? null : () => _save(fee, rate),
            ),
          ],
        ],
      ),
    );
  }

  Widget _when(AppLocalizations l10n, AdminFeeType fee) => FieldPair(
        first: LabeledDropdown<FeeUnit>(
          label: l10n.adminFeeSettingsFormUnit,
          value: _pickedUnit ?? fee.unit,
          options: [for (final unit in FeeUnit.values) (unit, feeUnitLabel(l10n, unit))],
          onChanged: (unit) => setState(() => _pickedUnit = unit),
        ),
        second: DateFilterField(
          label: l10n.adminFeeSettingsFormStartDate,
          hint: l10n.adminFeeSettingsFormStartDateHint,
          value: _startDate,
          onChanged: (day) => setState(() => _startDate = day),
        ),
      );
}
