import 'package:equatable/equatable.dart';

import 'fee_type_entities.dart';

const kFeeKeyMaxLength = 64;
const kFeeLabelMaxLength = 128;

/// The server also wants at least two characters.
final _keyPattern = RegExp(r'^[a-z][a-z0-9_]{1,63}$');

bool isValidFeeKey(String key) => _keyPattern.hasMatch(key);

/// Key suggested for a fee named [labelEn].
String slugFeeKey(String labelEn) {
  final slug =
      labelEn.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
  return slug.length > kFeeKeyMaxLength ? slug.substring(0, kFeeKeyMaxLength) : slug;
}

/// A fee as typed into the create / edit form.
class FeeTypeDraft extends Equatable {
  const FeeTypeDraft({
    required this.key,
    required this.labelBn,
    required this.labelEn,
    required this.calculation,
    required this.unit,
    required this.isRecurring,
    required this.isPayOnce,
    required this.group,
  });

  const FeeTypeDraft.empty()
      : this(
          key: '',
          labelBn: '',
          labelEn: '',
          calculation: FeeCalculation.fixed,
          unit: FeeUnit.taka,
          isRecurring: false,
          isPayOnce: false,
          group: FeeGroup.other,
        );

  FeeTypeDraft.of(AdminFeeType fee)
      : this(
          key: fee.key,
          labelBn: fee.labelBn,
          labelEn: fee.labelEn,
          calculation: fee.calculation,
          unit: fee.unit,
          isRecurring: fee.isRecurring,
          isPayOnce: fee.isPayOnce,
          group: fee.group,
        );

  final String key;
  final String labelBn;
  final String labelEn;
  final FeeCalculation calculation;
  final FeeUnit unit;
  final bool isRecurring;
  final bool isPayOnce;
  final FeeGroup group;

  FeeTypeDraft copyWith({
    String? key,
    String? labelBn,
    String? labelEn,
    FeeCalculation? calculation,
    FeeUnit? unit,
    bool? isRecurring,
    bool? isPayOnce,
    FeeGroup? group,
  }) =>
      FeeTypeDraft(
        key: key ?? this.key,
        labelBn: labelBn ?? this.labelBn,
        labelEn: labelEn ?? this.labelEn,
        calculation: calculation ?? this.calculation,
        unit: unit ?? this.unit,
        isRecurring: isRecurring ?? this.isRecurring,
        isPayOnce: isPayOnce ?? this.isPayOnce,
        group: group ?? this.group,
      );

  /// What may still change once the fee exists; key and kind are fixed.
  Map<String, Object> get _editable => {
        'label_bn': labelBn,
        'label_en': labelEn,
        'unit': unit.name,
        'is_recurring': isRecurring,
        'is_pay_once': isPayOnce,
        'fee_category': group.name,
      };

  Map<String, Object> toCreateBody() =>
      {'key': key, 'calculation_type': calculation.apiValue, ..._editable};

  Map<String, Object> changesFrom(AdminFeeType fee) {
    final before = FeeTypeDraft.of(fee)._editable;
    return {
      for (final entry in _editable.entries)
        if (before[entry.key] != entry.value) entry.key: entry.value,
    };
  }

  @override
  List<Object?> get props => [key, labelBn, labelEn, calculation, unit, isRecurring, isPayOnce, group];
}

/// A new rate for a fee. All its figures are saved together.
class FeeRateInput extends Equatable {
  const FeeRateInput({required this.parts, this.unit, this.startDate});

  final Map<FeeRatePart, num> parts;
  final FeeUnit? unit;

  /// `yyyy-MM-dd`; today when null.
  final String? startDate;

  bool isCompleteFor(FeeCalculation calculation) {
    switch (calculation) {
      case FeeCalculation.unknown:
        return false;
      case FeeCalculation.variable:
        final min = parts[FeeRatePart.minimum];
        final max = parts[FeeRatePart.maximum];
        return (min != null || max != null) && (min == null || max == null || max >= min);
      case FeeCalculation.fixed || FeeCalculation.tiered || FeeCalculation.headAdditional:
        return calculation.parts.every(parts.containsKey) && (parts[FeeRatePart.baseThreshold] ?? 1) > 0;
    }
  }

  Map<String, Object> toBody() => {
        for (final entry in parts.entries) entry.key.apiField: entry.value,
        if (unit case final unit?) 'unit': unit.name,
        if (startDate case final day?) 'start_date': day,
      };

  @override
  List<Object?> get props => [parts, unit, startDate];
}

/// What the calculator asks with; which one counts depends on the fee's kind.
class FeeCalculationInput extends Equatable {
  const FeeCalculationInput({this.landSize, this.additionalHeads, this.amount});

  final num? landSize;
  final int? additionalHeads;
  final num? amount;

  Map<String, Object> toBody() => {
        if (landSize case final size?) 'land_size': size,
        if (additionalHeads case final heads?) 'additional_heads': heads,
        if (amount case final amount?) 'amount': amount,
      };

  @override
  List<Object?> get props => [landSize, additionalHeads, amount];
}
