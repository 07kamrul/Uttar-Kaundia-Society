import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/finance_entities.dart';
import '../bloc/finance_bloc.dart';
import 'code_point_limit_formatter.dart';

/// Longest category name the server takes.
const _labelMaxLength = 255;

/// Category of a transaction, with adding a new one for who may change the
/// settings lists.
class FinanceCategoryField extends StatefulWidget {
  const FinanceCategoryField({
    super.key,
    required this.bloc,
    required this.options,
    required this.type,
    required this.value,
    required this.onChanged,
    required this.canAdd,
  });

  final FinanceBloc bloc;
  final List<FinanceCategory> options;
  final FinanceType type;
  final int? value;
  final ValueChanged<int?> onChanged;
  final bool canAdd;

  @override
  State<FinanceCategoryField> createState() => _FinanceCategoryFieldState();
}

class _FinanceCategoryFieldState extends State<FinanceCategoryField> {
  final _newLabel = TextEditingController();
  bool _isAdding = false;
  bool _hasFailed = false;

  @override
  void dispose() {
    _newLabel.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_isAdding || _newLabel.text.trim().isEmpty) return;
    setState(() {
      _isAdding = true;
      _hasFailed = false;
    });
    final done = Completer<FinanceCategory?>();
    widget.bloc.add(FinanceCategoryAdded(label: _newLabel.text, type: widget.type, completer: done));
    final added = await done.future;
    if (!mounted) return;
    setState(() {
      _isAdding = false;
      _hasFailed = added == null;
    });
    if (added == null) return;
    _newLabel.clear();
    widget.onChanged(added.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        DropdownButtonFormField<int>(
          key: const Key('financeCategory'),
          initialValue: widget.value,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.adminFinanceManagementFormCategory,
            prefixIcon: const Icon(Icons.sell_outlined),
          ),
          items: [
            for (final c in widget.options)
              DropdownMenuItem(value: c.id, child: Text(c.label, maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
          validator: (id) => id == null ? l10n.adminFinanceManagementErrorsCategoryRequired : null,
          onChanged: widget.onChanged,
        ),
        if (widget.canAdd) _newCategory(l10n),
      ],
    );
  }

  Widget _newCategory(AppLocalizations l10n) => TextField(
        key: const Key('financeNewCategory'),
        controller: _newLabel,
        readOnly: _isAdding,
        inputFormatters: const [CodePointLimitFormatter(_labelMaxLength)],
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: l10n.adminFinanceManagementFormAddCategory,
          errorText: _hasFailed ? l10n.adminFinanceManagementErrorsCategoryAddFailed : null,
          suffixIcon: IconButton(
            key: const Key('financeNewCategoryAdd'),
            tooltip: l10n.adminFinanceManagementFormAddCategory,
            icon: const Icon(Icons.add),
            onPressed: _isAdding ? null : _add,
          ),
        ),
        onSubmitted: (_) => _add(),
      );
}
