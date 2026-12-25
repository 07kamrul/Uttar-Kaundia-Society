import 'package:flutter/material.dart';

import '../../../governance/pages/governance_widgets.dart';
import '../../domain/fee_rate_logic.dart' show isoDay;

/// Date field that shows the day in words, stays inside [min]..[max] and can be
/// emptied again. [value], [min] and [max] are `yyyy-MM-dd` or empty.
class DateFilterField extends StatelessWidget {
  const DateFilterField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = '',
    this.max = '',
    this.clearable = true,
    this.hint,
  });

  final String label;
  final String value;

  /// Null disables the field.
  final ValueChanged<String>? onChanged;
  final String min;
  final String max;
  final bool clearable;
  final String? hint;

  static final _first = DateTime(2000);
  static final _last = DateTime(2100);

  Future<void> _pick(BuildContext context, ValueChanged<String> onPicked) async {
    final first = DateTime.tryParse(min) ?? _first;
    final last = DateTime.tryParse(max) ?? _last;
    final wanted = DateTime.tryParse(value) ?? DateTime.now();
    final initial = wanted.isBefore(first) ? first : (wanted.isAfter(last) ? last : wanted);
    final picked = await showDatePicker(context: context, initialDate: initial, firstDate: first, lastDate: last);
    if (picked != null) onPicked(isoDay(picked));
  }

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final canClear = clearable && value.isNotEmpty && change != null;
    return Semantics(
      button: true,
      enabled: change != null,
      child: InkWell(
        onTap: change == null ? null : () => _pick(context, change),
        child: InputDecorator(
          isEmpty: value.isEmpty,
          decoration: InputDecoration(
            labelText: label,
            helperText: hint,
            helperMaxLines: 3,
            enabled: change != null,
            suffixIcon: canClear
                ? IconButton(
                    tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                    icon: const Icon(Icons.close),
                    onPressed: () => change(''),
                  )
                : const Icon(Icons.event_outlined),
          ),
          child: value.isEmpty ? null : Text(govDate(context, value)),
        ),
      ),
    );
  }
}
