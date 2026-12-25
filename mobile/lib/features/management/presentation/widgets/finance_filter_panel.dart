import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/finance_entities.dart';
import '../bloc/finance_bloc.dart';
import '../finance_texts.dart';
import 'date_filter_field.dart';
import 'management_page_kit.dart';

/// Status, type, category, date range and search of the ledger.
class FinanceFilterPanel extends StatefulWidget {
  const FinanceFilterPanel({super.key, required this.bloc, required this.state});

  final FinanceBloc bloc;
  final FinanceState state;

  @override
  State<FinanceFilterPanel> createState() => _FinanceFilterPanelState();
}

class _FinanceFilterPanelState extends State<FinanceFilterPanel> {
  final _search = TextEditingController();

  FinanceState get _state => widget.state;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _apply({FinanceStatus? status, FinanceType? type, int? category}) => widget.bloc.add(FinanceFiltersChanged(
        statusFilter: status,
        typeFilter: type,
        categoryFilter: category,
        search: _search.text.trim(),
      ));

  void _applySearch() =>
      _apply(status: _state.statusFilter, type: _state.typeFilter, category: _state.categoryFilter);

  void _dates({String? from, String? to}) => widget.bloc
    ..add(FinanceDateRangeChanged(from: from, to: to))
    ..add(const FinanceRefreshRequested());

  void _reset() {
    _search.clear();
    widget.bloc.add(const FinanceFiltersReset());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilterPanel(
      fields: [
        _statusField(l10n),
        _typeField(l10n),
        _categoryField(l10n),
        DateFilterField(
          label: l10n.adminAuditLogFiltersDateFrom,
          value: _state.dateFrom,
          max: _state.dateTo,
          onChanged: (day) => _dates(from: day),
        ),
        DateFilterField(
          label: l10n.adminAuditLogFiltersDateTo,
          value: _state.dateTo,
          min: _state.dateFrom,
          onChanged: (day) => _dates(to: day),
        ),
        TextField(
          key: const Key('financeSearch'),
          controller: _search,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: l10n.adminFinanceManagementFiltersSearch,
            prefixIcon: const Icon(Icons.search),
          ),
          onSubmitted: (_) => _applySearch(),
        ),
      ],
      actions: [
        AppButton(
          label: l10n.adminFinanceManagementFiltersReset,
          variant: AppButtonVariant.ghost,
          icon: Icons.restart_alt,
          onPressed: _reset,
        ),
        AppButton(
          label: l10n.adminFinanceManagementFiltersApply,
          variant: AppButtonVariant.secondary,
          icon: Icons.filter_alt_outlined,
          onPressed: _applySearch,
        ),
      ],
    );
  }

  Widget _statusField(AppLocalizations l10n) => LabeledDropdown<FinanceStatus>(
        label: l10n.adminFinanceManagementLedgerStatus,
        value: _state.statusFilter,
        prefixIcon: Icons.flag_outlined,
        options: [
          (null, l10n.adminFinanceManagementStatusAll),
          for (final status in FinanceStatus.values)
            if (status != FinanceStatus.unknown) (status, financeStatusLabel(l10n, status)),
        ],
        onChanged: (status) => _apply(status: status, type: _state.typeFilter, category: _state.categoryFilter),
      );

  Widget _typeField(AppLocalizations l10n) => LabeledDropdown<FinanceType>(
        label: l10n.adminFinanceManagementFiltersType,
        value: _state.typeFilter,
        prefixIcon: Icons.swap_vert_rounded,
        options: [
          (null, l10n.adminFinanceManagementFiltersAllTypes),
          (FinanceType.income, l10n.adminFinanceManagementTypeIncome),
          (FinanceType.expense, l10n.adminFinanceManagementTypeExpense),
        ],
        onChanged: (type) => _apply(status: _state.statusFilter, type: type),
      );

  Widget _categoryField(AppLocalizations l10n) {
    final categories = [
      for (final c in _state.categories)
        if (_state.typeFilter == null || c.type == _state.typeFilter) c,
    ];
    final isListed = categories.any((c) => c.id == _state.categoryFilter);
    return LabeledDropdown<int>(
      label: l10n.adminFinanceManagementFiltersCategory,
      value: isListed ? _state.categoryFilter : null,
      prefixIcon: Icons.sell_outlined,
      options: [
        (null, l10n.adminFinanceManagementFiltersAllCategories),
        for (final c in categories) (c.id, '${c.label} (${financeTypeLabel(l10n, c.type)})'),
      ],
      onChanged: (category) =>
          _apply(status: _state.statusFilter, type: _state.typeFilter, category: category),
    );
  }
}
