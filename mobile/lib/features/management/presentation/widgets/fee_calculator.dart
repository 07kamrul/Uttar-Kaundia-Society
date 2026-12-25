import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/network/api_error_messages.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../domain/fee_type_draft.dart';
import '../../domain/fee_type_entities.dart';
import '../../domain/finance_rules.dart';
import '../bloc/fee_calculator_cubit.dart';
import '../fee_type_texts.dart';
import 'fee_amount_field.dart';
import 'management_page_kit.dart';
import 'management_widgets.dart';

const _noRateInForce = 409;

/// Shows what a member would be charged today. Needs a [FeeCalculatorCubit]
/// above it.
class FeeCalculator extends StatefulWidget {
  const FeeCalculator({super.key, required this.fees});

  final List<AdminFeeType> fees;

  @override
  State<FeeCalculator> createState() => _FeeCalculatorState();
}

class _FeeCalculatorState extends State<FeeCalculator> {
  final _input = TextEditingController();
  String? _picked;

  /// Until a fee is picked: the first tiered one with a rate, else the first
  /// one with a rate.
  AdminFeeType? get _fee {
    final rated = widget.fees.where((fee) => fee.latestRate != null);
    return widget.fees.where((fee) => fee.key == _picked).firstOrNull ??
        rated.where((fee) => fee.calculation == FeeCalculation.tiered).firstOrNull ??
        rated.firstOrNull;
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _choose(String? key) {
    _input.clear();
    setState(() => _picked = key);
    context.read<FeeCalculatorCubit>().clear();
  }

  /// Null while there is nothing to ask the server yet.
  FeeCalculationInput? _question(AdminFeeType fee) {
    final value = parseFinanceAmount(_input.text);
    switch (fee.calculation) {
      case FeeCalculation.tiered:
        return value == null ? null : FeeCalculationInput(landSize: value);
      case FeeCalculation.variable:
        return value == null ? null : FeeCalculationInput(amount: value);
      case FeeCalculation.headAdditional:
        final heads = _input.text.trim().isEmpty ? 0 : parseFinanceAmount(_input.text, allowZero: true);
        return heads == null ? null : FeeCalculationInput(additionalHeads: heads.toInt());
      case FeeCalculation.fixed || FeeCalculation.unknown:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fee = _fee;
    return AppCard(
      child: BlocBuilder<FeeCalculatorCubit, FeeCalculatorState>(
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            KeyedSubtree(
              key: const Key('feeCalcKey'),
              child: LabeledDropdown<String>(
                label: l10n.adminFeeSettingsFormKey,
                value: fee?.key,
                options: [for (final f in widget.fees) (f.key, feeTypeLabel(l10n, f))],
                onChanged: _choose,
              ),
            ),
            if (fee != null) ..._answer(context, l10n, fee, state),
          ],
        ),
      ),
    );
  }

  List<Widget> _answer(BuildContext context, AppLocalizations l10n, AdminFeeType fee, FeeCalculatorState state) {
    if (fee.calculation == FeeCalculation.fixed || fee.calculation == FeeCalculation.unknown) {
      return [_result(l10n, feeSummary(l10n, fee))];
    }
    final question = _question(fee);
    final total = state.total;
    return [
      FeeAmountField(
        key: const Key('feeCalcInput'),
        controller: _input,
        label: switch (fee.calculation) {
          FeeCalculation.tiered => l10n.adminFeeSettingsCalculatorLandSize,
          FeeCalculation.headAdditional => l10n.adminFeeSettingsCalculatorAdditionalHeads,
          _ => l10n.adminFeeSettingsCalculatorAmount,
        },
        isWhole: fee.calculation == FeeCalculation.headAdditional,
        onChanged: () {
          setState(() {});
          context.read<FeeCalculatorCubit>().clear();
        },
      ),
      _result(l10n, total == null ? '—' : taka(total, locale: govLang(context))),
      if (state.error case final error?)
        ManagementCallout(message: _errorText(l10n, error), icon: Icons.error_outline, error: true),
      AppButton(
        key: const Key('feeCalcButton'),
        label: l10n.adminFeeSettingsCalcButton,
        variant: AppButtonVariant.secondary,
        loading: state.isBusy,
        onPressed: fee.isMissingRate || question == null
            ? null
            : () => context.read<FeeCalculatorCubit>().calculate(fee.key, question),
      ),
    ];
  }

  String _errorText(AppLocalizations l10n, Object error) =>
      error is ApiException && error.statusCode == _noRateInForce
          ? l10n.adminFeeSettingsCalcUnavailable
          : apiErrorMessage(l10n, error);

  Widget _result(AppLocalizations l10n, String text) => Semantics(
        liveRegion: true,
        child: InfoRow(label: l10n.adminFeeSettingsCalculatorFee, value: text),
      );
}
