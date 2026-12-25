import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/finance_entities.dart';
import '../../domain/payment_entities.dart';
import '../bloc/fund_transparency_bloc.dart';
import 'member_ui.dart';

const _typingPause = Duration(milliseconds: 400);

/// Search, type and category, with more filters behind a toggle and the
/// active ones as removable chips.
class FundLedgerFilterCard extends StatefulWidget {
  const FundLedgerFilterCard({super.key, required this.state, required this.lang});

  final FundTransparencyState state;
  final String lang;

  @override
  State<FundLedgerFilterCard> createState() => _FundLedgerFilterCardState();
}

class _FundLedgerFilterCardState extends State<FundLedgerFilterCard> {
  bool _showAll = false;

  FundTransparencyState get _state => widget.state;

  /// Sends the current filters with the given ones replaced.
  void _change({
    FinanceType? Function()? type,
    String? search,
    String? categoryId,
    String? minAmount,
    String? maxAmount,
    String? reference,
    String? approvedByName,
    String? dateFrom,
    String? dateTo,
    bool typing = false,
  }) {
    final bloc = context.read<FundTransparencyBloc>();
    final now = bloc.state;
    bloc.add(FundLedgerFiltersChanged(
      type: type == null ? now.typeFilter : type(),
      search: search ?? now.search,
      categoryId: categoryId ?? now.categoryId,
      minAmount: minAmount ?? now.minAmount,
      maxAmount: maxAmount ?? now.maxAmount,
      reference: reference ?? now.reference,
      approvedByName: approvedByName ?? now.approvedByName,
      dateFrom: dateFrom,
      dateTo: dateTo,
      wait: typing ? _typingPause : Duration.zero,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AppCard(
      title: loc.memberFundTransparencyFiltersTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldGrid(children: [
            SyncedTextField(
              key: const Key('fundSearch'),
              value: _state.search ?? '',
              label: loc.memberFundTransparencyFiltersSearch,
              hint: loc.memberFundTransparencyFiltersSearchPlaceholder,
              icon: Icons.search,
              textInputAction: TextInputAction.search,
              onChanged: (v) => _change(search: v, typing: true),
            ),
            _typeField(loc),
            _categoryField(loc),
            if (_showAll) ..._moreFields(loc),
          ]),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _showAll = !_showAll),
              icon: Icon(_showAll ? Icons.expand_less : Icons.expand_more),
              label: Text(_showAll
                  ? loc.memberFundTransparencyFiltersHideAdvanced
                  : loc.memberFundTransparencyFiltersShowAdvanced),
            ),
          ),
          if (_state.hasFilters) _chips(loc),
        ],
      ),
    );
  }

  Widget _typeField(AppLocalizations loc) => KeyedSubtree(
        key: const Key('fundType'),
        child: DropdownButtonFormField<FinanceType?>(
          key: ValueKey(_state.typeFilter),
          initialValue: _state.typeFilter,
          isExpanded: true,
          decoration: InputDecoration(labelText: loc.memberFundTransparencyFiltersType),
          items: [
            DropdownMenuItem(value: null, child: Text(loc.memberFundTransparencyFiltersAllTypes)),
            for (final type in const [FinanceType.income, FinanceType.expense])
              DropdownMenuItem(value: type, child: Text(_typeLabel(loc, type))),
          ],
          onChanged: (v) => _change(type: () => v),
        ),
      );

  Widget _categoryField(AppLocalizations loc) {
    final names = _categoryNames();
    return KeyedSubtree(
      key: const Key('fundCategory'),
      child: DropdownButtonFormField<String>(
        key: ValueKey(_state.categoryId),
        initialValue: _state.categoryId,
        isExpanded: true,
        decoration: InputDecoration(labelText: loc.memberFundTransparencyFiltersCategory),
        items: [
          DropdownMenuItem(value: '', child: Text(loc.memberFundTransparencyFiltersAllCategories)),
          for (final MapEntry(:key, :value) in names.entries)
            DropdownMenuItem(value: key, child: Text(value, overflow: TextOverflow.ellipsis)),
        ],
        onChanged: (v) => _change(categoryId: v ?? ''),
      ),
    );
  }

  /// Categories of the period. The chosen one stays listed even when a new
  /// period has no entries in it.
  Map<String, String> _categoryNames() {
    final summary = _state.summary;
    final names = {
      for (final row in [...?summary?.incomeByCategory, ...?summary?.expenseByCategory])
        if (row.categoryId != null) row.categoryId!: row.category,
    };
    final chosen = _state.categoryId;
    if (chosen.isEmpty || names.containsKey(chosen)) return names;
    final entry = _state.ledger?.items.where((t) => t.categoryId == chosen).firstOrNull;
    return {...names, chosen: entry?.categoryLabel ?? '#${bnNumber(chosen, locale: widget.lang)}'};
  }

  List<Widget> _moreFields(AppLocalizations loc) {
    final from = _state.ledgerDateFrom ?? '';
    final to = _state.ledgerDateTo ?? '';
    const amountKeyboard = TextInputType.numberWithOptions(decimal: true);
    return [
      DatePickerField(
        label: loc.memberFundTransparencyFiltersDateFrom,
        value: from,
        lastDate: DateTime.tryParse(to),
        onPicked: (v) => _change(dateFrom: v),
      ),
      DatePickerField(
        label: loc.memberFundTransparencyFiltersDateTo,
        value: to,
        firstDate: DateTime.tryParse(from),
        onPicked: (v) => _change(dateTo: v),
      ),
      SyncedTextField(
        key: const Key('fundMin'),
        value: _state.minAmount,
        label: '${loc.memberFundTransparencyFiltersMin} (৳)',
        keyboardType: amountKeyboard,
        onChanged: (v) => _change(minAmount: v, typing: true),
      ),
      SyncedTextField(
        key: const Key('fundMax'),
        value: _state.maxAmount,
        label: '${loc.memberFundTransparencyFiltersMax} (৳)',
        keyboardType: amountKeyboard,
        onChanged: (v) => _change(maxAmount: v, typing: true),
      ),
      SyncedTextField(
        key: const Key('fundReference'),
        value: _state.reference,
        label: loc.memberFundTransparencyFiltersReference,
        onChanged: (v) => _change(reference: v, typing: true),
      ),
      SyncedTextField(
        key: const Key('fundApprover'),
        value: _state.approvedByName,
        label: loc.memberFundTransparencyFiltersApprovedBy,
        onChanged: (v) => _change(approvedByName: v, typing: true),
      ),
    ];
  }

  Widget _chips(AppLocalizations loc) {
    final s = _state;
    final lang = widget.lang;
    final type = s.typeFilter;
    final min = s.minAmountValue;
    final max = s.maxAmountValue;
    final search = (s.search ?? '').trim();
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (type != null) _chip('type', _typeLabel(loc, type), () => _change(type: () => null)),
        if (s.categoryId.isNotEmpty)
          _chip('category', _categoryNames()[s.categoryId]!, () => _change(categoryId: '')),
        if (search.isNotEmpty) _chip('search', '"$search"', () => _change(search: '')),
        if (s.hasDateFilter)
          _chip(
            'dates',
            '${_date(s.ledgerDateFrom)} – ${_date(s.ledgerDateTo)}',
            () => _change(
              dateFrom: s.summary?.periodDateFrom ?? '',
              dateTo: s.summary?.periodDateTo ?? '',
            ),
          ),
        if (min != null)
          _chip('min', '≥ ${formatTakaCompact(min, lang)}', () => _change(minAmount: '')),
        if (max != null)
          _chip('max', '≤ ${formatTakaCompact(max, lang)}', () => _change(maxAmount: '')),
        if (s.reference.trim().isNotEmpty)
          _chip('reference', s.reference.trim(), () => _change(reference: '')),
        if (s.approvedByName.trim().isNotEmpty)
          _chip(
            'approver',
            '${loc.memberFundTransparencyFiltersApprovedBy}: ${s.approvedByName.trim()}',
            () => _change(approvedByName: ''),
          ),
        TextButton(
          key: const Key('fundClearAll'),
          onPressed: () =>
              context.read<FundTransparencyBloc>().add(const FundLedgerFiltersCleared()),
          child: Text(loc.memberFundTransparencyFiltersClearAll),
        ),
      ],
    );
  }

  Widget _chip(String name, String label, VoidCallback onRemove) => ActionChip(
        key: Key('fundChip_$name'),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 4),
            const Icon(Icons.close, size: 16),
          ],
        ),
        onPressed: onRemove,
      );

  String _date(String? iso) {
    final date = DateTime.tryParse(iso ?? '');
    return date == null ? '…' : bnDate(date, locale: widget.lang, short: true);
  }
}

String _typeLabel(AppLocalizations loc, FinanceType type) => type == FinanceType.income
    ? loc.memberFundTransparencyTypeIncome
    : loc.memberFundTransparencyTypeExpense;
