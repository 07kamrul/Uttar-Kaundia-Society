import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../applicant/domain/application_review.dart';
import '../../../applicant/presentation/widgets/correction_banner.dart' show correctionFieldLabel;

/// Checklist of the form sections an applicant has to correct. Reports them in
/// their canonical order, so the e-mail and the applicant page agree.
class CorrectionFieldsPicker extends StatefulWidget {
  const CorrectionFieldsPicker({super.key, required this.onChanged});

  final ValueChanged<List<CorrectionField>> onChanged;

  @override
  State<CorrectionFieldsPicker> createState() => _CorrectionFieldsPickerState();
}

class _CorrectionFieldsPickerState extends State<CorrectionFieldsPicker> {
  Set<CorrectionField> _picked = const {};

  void _toggle(CorrectionField field) {
    setState(() => _picked = _picked.contains(field) ? _picked.difference({field}) : {..._picked, field});
    widget.onChanged([
      for (final f in CorrectionField.values)
        if (_picked.contains(f)) f,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(loc.applicationPickerLegend, style: theme.textTheme.titleSmall),
        Text(loc.applicationPickerHint, style: theme.textTheme.bodySmall),
        for (final field in CorrectionField.values)
          CheckboxListTile(
            key: Key('cf_${field.apiValue}'),
            value: _picked.contains(field),
            onChanged: (_) => _toggle(field),
            title: Text(correctionFieldLabel(loc, field)),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}
