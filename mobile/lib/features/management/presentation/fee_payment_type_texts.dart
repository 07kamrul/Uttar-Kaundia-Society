import '../../../l10n/app_localizations.dart';
import '../domain/fee_type_entities.dart';

/// Fee types members could always pay, in the order the filter lists them.
const _knownTypes = ['installment', 'picnic', 'maintenance', 'development', 'donation', 'extra'];

/// Every fee type the ledger can be filtered by: the known ones, the
/// committee's catalogue and types that only occur in [usedKeys].
List<(String, String)> feePaymentTypeOptions(
  AppLocalizations l10n,
  String lang, {
  required List<AdminFeeType> catalog,
  required Iterable<String> usedKeys,
}) {
  final keys = <String>{..._knownTypes, for (final fee in catalog) fee.key, ...usedKeys.where((k) => k.isNotEmpty)};
  return [for (final key in keys) (key, feePaymentTypeLabel(l10n, lang, key, catalog))];
}

String feePaymentTypeLabel(AppLocalizations l10n, String lang, String key, List<AdminFeeType> catalog) =>
    switch (key) {
      'installment' => l10n.memberFeesTypesInstallmentLabel,
      'picnic' => l10n.memberFeesTypesPicnicLabel,
      'maintenance' => l10n.memberFeesTypesMaintenanceLabel,
      'development' => l10n.memberFeesTypesDevelopmentLabel,
      'donation' => l10n.memberFeesTypesDonationLabel,
      'extra' => l10n.memberFeesTypesExtraLabel,
      _ => catalog.where((fee) => fee.key == key).firstOrNull?.label(lang) ?? _words(key),
    };

/// `road_repair` -> `Road Repair`: the only name left for a fee type that is
/// neither known nor readable in the catalogue.
String _words(String key) => [
      for (final word in key.split('_'))
        if (word.isNotEmpty) word[0].toUpperCase() + word.substring(1),
    ].join(' ');
