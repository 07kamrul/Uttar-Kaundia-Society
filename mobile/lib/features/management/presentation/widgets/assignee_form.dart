import 'package:flutter/material.dart';

import '../../../../core/validation/bd_input.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_widgets.dart' show GovField;
import 'membership_governance_widgets.dart' show GovernanceError;

/// Database number typed in a field (Bangla digits too), null when it is none.
int? typedId(String text) {
  final id = int.tryParse(toAsciiDigits(text.trim()));
  return id != null && id > 0 ? id : null;
}

/// Names the admin who handles something, by ID. A refused ID stays typed.
class AssigneeForm extends StatefulWidget {
  const AssigneeForm({
    super.key,
    required this.label,
    required this.buttonLabel,
    required this.isSaving,
    required this.isLocked,
    required this.errorText,
    required this.onAssign,
    this.fieldKey,
    this.buttonKey,
  });

  final String label;
  final String buttonLabel;
  final bool isSaving;
  final bool isLocked;
  final String? errorText;
  final Future<bool> Function(int adminId) onAssign;
  final Key? fieldKey;
  final Key? buttonKey;

  @override
  State<AssigneeForm> createState() => _AssigneeFormState();
}

class _AssigneeFormState extends State<AssigneeForm> {
  final _form = GlobalKey<FormState>();
  final _adminId = TextEditingController();

  @override
  void dispose() {
    _adminId.dispose();
    super.dispose();
  }

  Future<void> _assign() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final ok = await widget.onAssign(typedId(_adminId.text)!);
    if (ok && mounted) _adminId.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 8),
        GovField(
          key: widget.fieldKey,
          controller: _adminId,
          label: widget.label,
          keyboardType: TextInputType.number,
          validator: (text) => typedId(text ?? '') == null ? l.govFieldRequired : null,
        ),
        if (widget.errorText != null) ...[GovernanceError(widget.errorText!), const SizedBox(height: 12)],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            key: widget.buttonKey,
            label: widget.buttonLabel,
            icon: Icons.person_add_alt,
            loading: widget.isSaving,
            onPressed: widget.isLocked ? null : _assign,
          ),
        ),
      ]),
    );
  }
}
