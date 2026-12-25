import '../../../l10n/app_localizations.dart';
import '../domain/finance_entities.dart';
import 'widgets/society_costs_widgets.dart';

/// A cell starting with one of these would run as a formula in a spreadsheet.
final _formulaStart = RegExp(r'^[=+\-@\t\r]');

String _cell(String text) {
  final safe = _formulaStart.hasMatch(text) ? "'$text" : text;
  return '"${safe.replaceAll('"', '""')}"';
}

/// The listed costs as CSV, with the columns of the web export.
String societyCostsCsv(AppLocalizations loc, List<SocietyCost> costs) {
  final rows = [
    [
      loc.adminSocietyCostsTableTitle,
      loc.adminSocietyCostsTableCategory,
      loc.adminSocietyCostsTableAmount,
      loc.adminSocietyCostsTableDate,
      loc.adminSocietyCostsTableSource,
      loc.adminSocietyCostsTableSplit,
    ],
    for (final cost in costs)
      [
        cost.title,
        cost.categoryLabel ?? '',
        cost.totalAmount.toStringAsFixed(2),
        cost.incurredDate,
        societySourceLabel(loc, cost.paymentSource),
        switch (cost.split) {
          null => loc.adminSocietyCostsNotBilled,
          final split => '${societySplitMethodLabel(loc, split.splitMethod)} (${split.shares.length})',
        },
      ],
  ];
  return rows.map((row) => row.map(_cell).join(',')).join('\n');
}
