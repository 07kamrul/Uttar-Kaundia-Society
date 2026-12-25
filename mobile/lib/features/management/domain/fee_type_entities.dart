import 'package:equatable/equatable.dart';

import '../../registers/data/registers_json.dart';

/// One figure of a fee rate; [apiField] is its name when a new rate is saved.
enum FeeRatePart {
  amount('value'),
  baseAmount('base_amount'),
  additionalRate('additional_rate'),
  baseThreshold('base_threshold'),
  head('head_fee'),
  additionalHead('additional_head_fee'),
  minimum('min_amount'),
  maximum('max_amount');

  const FeeRatePart(this.apiField);

  final String apiField;
}

/// How a fee is worked out (backend services/fee_catalog.py) and the figures
/// such a rate consists of.
enum FeeCalculation {
  fixed('fixed', [FeeRatePart.amount]),
  tiered('tiered', [FeeRatePart.baseAmount, FeeRatePart.additionalRate, FeeRatePart.baseThreshold]),
  headAdditional('head_additional', [FeeRatePart.head, FeeRatePart.additionalHead]),
  variable('variable', [FeeRatePart.minimum, FeeRatePart.maximum]),
  unknown('', []);

  const FeeCalculation(this.apiValue, this.parts);

  final String apiValue;
  final List<FeeRatePart> parts;

  static FeeCalculation fromApi(Object? raw) =>
      values.firstWhere((c) => c.apiValue == raw && c != unknown, orElse: () => unknown);

  /// The figure stored under the server's setting key, for example
  /// `gate_fee_base_threshold` or the older `picnic_additional_head_fee`.
  FeeRatePart partOf(String settingKey) => switch (this) {
        tiered when settingKey.endsWith('_additional_rate') => FeeRatePart.additionalRate,
        tiered when settingKey.endsWith('_base_threshold') => FeeRatePart.baseThreshold,
        tiered => FeeRatePart.baseAmount,
        headAdditional when settingKey.contains('_additional_head') => FeeRatePart.additionalHead,
        headAdditional => FeeRatePart.head,
        variable when settingKey.endsWith('_max') => FeeRatePart.maximum,
        variable => FeeRatePart.minimum,
        fixed || unknown => FeeRatePart.amount,
      };
}

/// Installment fees are paid with the monthly dues, the others separately.
enum FeeGroup {
  installment,
  other;

  static FeeGroup fromApi(Object? raw) => raw == installment.name ? installment : other;
}

enum FeeUnit {
  taka,
  percent;

  static FeeUnit fromApi(Object? raw) => raw == percent.name ? percent : taka;
}

/// The figures of a fee from [startDate] on. The server marks a rate that only
/// starts later as active at once, so what is in force is read from the dates.
class FeeRate extends Equatable {
  const FeeRate({required this.startDate, this.endDate, required this.parts});

  factory FeeRate.fromApi(Map<dynamic, dynamic> j, FeeCalculation calculation) => FeeRate(
        startDate: jsonStr(j['start_date']),
        endDate: blankToNull(jsonStrN(j['end_date'])),
        parts: {
          for (final entry in jsonMap(j['values']).entries) calculation.partOf('${entry.key}'): jsonNum(entry.value),
        },
      );

  final String startDate;
  final String? endDate;
  final Map<FeeRatePart, num> parts;

  bool startsAfter(String today) => startDate.compareTo(today) > 0;

  /// [today] lies within the dates of this rate (as the backend checks it).
  bool covers(String today) {
    final end = endDate;
    return !startsAfter(today) && (end == null || end.compareTo(today) >= 0);
  }

  @override
  List<Object?> get props => [startDate, endDate, parts];
}

/// The rate that applies on [today]: the newest one that has started and has
/// not ended.
FeeRate? feeRateInForce(Iterable<FeeRate> rates, String today) {
  FeeRate? best;
  for (final rate in rates) {
    if (!rate.covers(today)) continue;
    if (best == null || rate.startDate.compareTo(best.startDate) > 0) best = rate;
  }
  return best;
}

/// A fee the committee manages (GET /admin/fee-types).
class AdminFeeType extends Equatable {
  const AdminFeeType({
    required this.key,
    required this.labelBn,
    required this.labelEn,
    required this.calculation,
    required this.unit,
    required this.isRecurring,
    required this.isPayOnce,
    required this.group,
    required this.isActive,
    required this.latestRate,
    required this.paymentCount,
  });

  factory AdminFeeType.fromApi(Map<dynamic, dynamic> j) {
    final calculation = FeeCalculation.fromApi(j['calculation_type']);
    final rate = j['current_version'];
    return AdminFeeType(
      key: jsonStr(j['key']),
      labelBn: jsonStr(j['label_bn']),
      labelEn: jsonStr(j['label_en']),
      calculation: calculation,
      unit: FeeUnit.fromApi(j['unit']),
      isRecurring: j['is_recurring'] == true,
      isPayOnce: j['is_pay_once'] == true,
      group: FeeGroup.fromApi(j['fee_category']),
      isActive: j['is_active'] == true,
      latestRate: rate is Map ? FeeRate.fromApi(rate, calculation) : null,
      paymentCount: jsonInt(j['payment_count']),
    );
  }

  final String key;
  final String labelBn;
  final String labelEn;
  final FeeCalculation calculation;
  final FeeUnit unit;
  final bool isRecurring;
  final bool isPayOnce;
  final FeeGroup group;
  final bool isActive;

  /// The newest rate; it may only start in the future.
  final FeeRate? latestRate;

  /// Payments recorded for this fee so far.
  final int paymentCount;

  String label(String lang) => lang == 'bn' ? labelBn : labelEn;

  /// Members cannot pay a fee without a rate. Fees where the member enters the
  /// amount need none.
  bool get isMissingRate => calculation != FeeCalculation.variable && latestRate == null;

  @override
  List<Object?> get props =>
      [key, labelBn, labelEn, calculation, unit, isRecurring, isPayOnce, group, isActive, latestRate, paymentCount];
}
