import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/finance_rules.dart';

/// Number box that takes Bangla digits and says when the text is not a number
/// with at most two decimals.
class FeeAmountField extends StatelessWidget {
  const FeeAmountField({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.hint,
    this.isWhole = false,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;

  /// Whole numbers only, for counting people.
  final bool isWhole;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final text = controller.text.trim();
    final isBad = text.isNotEmpty && parseFinanceAmount(text, allowZero: true) == null;
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: !isWhole),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(isWhole ? '[0-9০-৯]' : '[0-9০-৯.,]'))],
      decoration: InputDecoration(
        labelText: label,
        helperText: hint,
        helperMaxLines: 4,
        errorText: isBad ? AppLocalizations.of(context).apiErrorInvalidInput : null,
        errorMaxLines: 3,
      ),
      onChanged: (_) => onChanged(),
    );
  }
}
