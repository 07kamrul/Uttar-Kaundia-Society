import '../../../core/format/bn_format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/fee_type_entities.dart';

/// Name of a fee. The built-in ones keep the wording used on this page.
String feeTypeLabel(AppLocalizations l10n, AdminFeeType fee) => switch (fee.key) {
      'monthly_subscription' => l10n.adminFeeSettingsKeysMonthlySubscription,
      'admission_fee' => l10n.adminFeeSettingsKeysAdmissionFee,
      'picnic_fee' => l10n.adminFeeSettingsKeysPicnicFee,
      _ => fee.label(l10n.localeName),
    };

String feeCalculationLabel(AppLocalizations l10n, FeeCalculation calculation) => switch (calculation) {
      FeeCalculation.fixed => l10n.adminFeeSettingsCalcTypesFixed,
      FeeCalculation.tiered => l10n.adminFeeSettingsCalcTypesTiered,
      FeeCalculation.headAdditional => l10n.adminFeeSettingsCalcTypesHeadAdditional,
      FeeCalculation.variable => l10n.adminFeeSettingsCalcTypesVariable,
      FeeCalculation.unknown => '—',
    };

String feeCalculationHint(AppLocalizations l10n, FeeCalculation calculation) => switch (calculation) {
      FeeCalculation.fixed => l10n.adminFeeSettingsCalcTypesFixedHint,
      FeeCalculation.tiered => l10n.adminFeeSettingsCalcTypesTieredHint,
      FeeCalculation.headAdditional => l10n.adminFeeSettingsCalcTypesHeadAdditionalHint,
      FeeCalculation.variable => l10n.adminFeeSettingsCalcTypesVariableHint,
      FeeCalculation.unknown => '',
    };

String feeGroupLabel(AppLocalizations l10n, FeeGroup group) => switch (group) {
      FeeGroup.installment => l10n.adminFeeSettingsGroupsInstallment,
      FeeGroup.other => l10n.adminFeeSettingsGroupsOther,
    };

String feeUnitLabel(AppLocalizations l10n, FeeUnit unit) => switch (unit) {
      FeeUnit.taka => l10n.adminFeeSettingsUnitsTaka,
      FeeUnit.percent => l10n.adminFeeSettingsUnitsPercent,
    };

String feeRatePartLabel(AppLocalizations l10n, FeeRatePart part) => switch (part) {
      FeeRatePart.amount => l10n.adminFeeSettingsFormValue,
      FeeRatePart.baseAmount => l10n.adminFeeSettingsFormBaseAmount,
      FeeRatePart.additionalRate => l10n.adminFeeSettingsFormAdditionalRate,
      FeeRatePart.baseThreshold => l10n.adminFeeSettingsFormBaseThreshold,
      FeeRatePart.head => l10n.adminFeeSettingsFormHeadFee,
      FeeRatePart.additionalHead => l10n.adminFeeSettingsFormAdditionalHeadFee,
      FeeRatePart.minimum => l10n.adminFeeSettingsCalcMin,
      FeeRatePart.maximum => l10n.adminFeeSettingsCalcMax,
    };

String? feeRatePartHint(AppLocalizations l10n, FeeRatePart part) => switch (part) {
      FeeRatePart.additionalRate => l10n.adminFeeSettingsFormAdditionalRateHint,
      FeeRatePart.additionalHead => l10n.adminFeeSettingsFormAdditionalHeadFeeHint,
      FeeRatePart.minimum => l10n.adminFeeSettingsFormBoundsHint,
      _ => null,
    };

/// One figure for the sentences below, which bring their own unit.
String _figure(num? value, String lang) =>
    value == null ? '—' : taka(value, locale: lang).replaceFirst('৳ ', '');

/// The figures of [rate] in one sentence.
String feeRateSummary(
  AppLocalizations l10n,
  FeeCalculation calculation,
  FeeUnit unit,
  Map<FeeRatePart, num> parts,
) {
  final lang = l10n.localeName;
  String figure(FeeRatePart part) => _figure(parts[part], lang);
  switch (calculation) {
    case FeeCalculation.fixed:
      final value = figure(FeeRatePart.amount);
      return unit == FeeUnit.percent ? '$value%' : l10n.adminFeeSettingsFixedSummary(value);
    case FeeCalculation.tiered:
      return l10n.adminFeeSettingsTieredSummary(
          figure(FeeRatePart.baseAmount), figure(FeeRatePart.additionalRate), figure(FeeRatePart.baseThreshold));
    case FeeCalculation.headAdditional:
      return l10n.adminFeeSettingsHeadSummary(figure(FeeRatePart.head), figure(FeeRatePart.additionalHead));
    case FeeCalculation.variable:
      final hasMin = parts.containsKey(FeeRatePart.minimum);
      final hasMax = parts.containsKey(FeeRatePart.maximum);
      if (hasMin && hasMax) {
        return l10n.adminFeeSettingsVariableRange(figure(FeeRatePart.minimum), figure(FeeRatePart.maximum));
      }
      if (hasMin) return l10n.adminFeeSettingsVariableMin(figure(FeeRatePart.minimum));
      if (hasMax) return l10n.adminFeeSettingsVariableMax(figure(FeeRatePart.maximum));
      return l10n.adminFeeSettingsCalcTypesVariable;
    case FeeCalculation.unknown:
      return '—';
  }
}

/// The newest rate of [fee]; a fee where members enter the amount needs none.
String feeSummary(AppLocalizations l10n, AdminFeeType fee) {
  final rate = fee.latestRate;
  if (rate == null && fee.calculation != FeeCalculation.variable) return '—';
  return feeRateSummary(l10n, fee.calculation, fee.unit, rate?.parts ?? const {});
}
