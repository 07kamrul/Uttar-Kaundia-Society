import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_error_messages.dart';
import '../../../core/network/api_exception.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/presentation/list_form_cubit.dart';
import '../domain/fee_type_draft.dart';
import '../domain/fee_type_entities.dart';
import '../presentation/bloc/fee_catalog_cubit.dart';
import '../presentation/fee_type_texts.dart';
import '../presentation/widgets/code_point_limit_formatter.dart';
import '../presentation/widgets/management_page_kit.dart';
import '../presentation/widgets/management_widgets.dart';

const _keyTakenStatus = 409;

/// Opens the create / edit form of a fee; answers its key once it is saved.
Future<String?> showFeeTypeForm(BuildContext context, FeeCatalogCubit cubit, {AdminFeeType? editing}) =>
    showFormSheet<String>(
      context,
      builder: (_) => BlocProvider.value(value: cubit, child: FeeTypeForm(editing: editing)),
    );

class FeeTypeForm extends StatefulWidget {
  const FeeTypeForm({super.key, this.editing});

  final AdminFeeType? editing;

  @override
  State<FeeTypeForm> createState() => _FeeTypeFormState();
}

class _FeeTypeFormState extends State<FeeTypeForm> {
  AdminFeeType? get _old => widget.editing;

  late FeeTypeDraft _draft = switch (_old) {
    final old? => FeeTypeDraft.of(old),
    null => const FeeTypeDraft.empty(),
  };
  late final _labelBn = TextEditingController(text: _draft.labelBn);
  late final _labelEn = TextEditingController(text: _draft.labelEn);
  late final _key = TextEditingController(text: _draft.key);
  bool _isKeyTyped = false;
  Object? _error;

  @override
  void dispose() {
    _labelBn.dispose();
    _labelEn.dispose();
    _key.dispose();
    super.dispose();
  }

  FeeTypeDraft get _typed =>
      _draft.copyWith(labelBn: _labelBn.text.trim(), labelEn: _labelEn.text.trim(), key: _key.text.trim());

  void _onLabelEn(String text) => setState(() {
        if (_old == null && !_isKeyTyped) _key.text = slugFeeKey(text);
      });

  String? _keyProblem(AppLocalizations l10n, List<AdminFeeType> fees) {
    final key = _key.text.trim();
    if (_old != null || key.isEmpty) return null;
    if (!isValidFeeKey(key)) return l10n.adminFeeSettingsNewFeeKeyInvalid;
    return fees.any((fee) => fee.key == key) ? l10n.adminFeeSettingsNewFeeKeyTaken : null;
  }

  bool _canSave(AppLocalizations l10n, List<AdminFeeType> fees) {
    final draft = _typed;
    final old = _old;
    if (draft.labelBn.isEmpty || draft.labelEn.isEmpty || draft.key.isEmpty) return false;
    if (old != null) return draft.changesFrom(old).isNotEmpty;
    return _keyProblem(l10n, fees) == null;
  }

  Future<void> _save() async {
    final cubit = context.read<FeeCatalogCubit>();
    final draft = _typed;
    setState(() => _error = null);
    final isDone = await cubit.save(draft, editing: _old);
    if (!mounted) return;
    if (isDone) return Navigator.of(context).pop(draft.key);
    setState(() => _error = cubit.state.actionError);
  }

  String _errorText(AppLocalizations l10n, Object error) =>
      _old == null && error is ApiException && error.statusCode == _keyTakenStatus
          ? l10n.adminFeeSettingsNewFeeKeyTaken
          : apiErrorMessage(l10n, error);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<FeeCatalogCubit, ListFormState<FeeCatalog>>(
      builder: (context, state) {
        final fees = state.data?.fees ?? const <AdminFeeType>[];
        return PopScope(
          canPop: !state.busy,
          child: FormSheet(
            icon: Icons.sell_outlined,
            title: _old == null ? l10n.adminFeeSettingsNewFeeTitle : l10n.adminFeeSettingsEditFeeTitle,
            subtitle: l10n.adminFeeSettingsNewFeeSubtitle,
            actions: [
              AppButton(
                key: const Key('feeTypeSave'),
                label: _old == null ? l10n.adminFeeSettingsNewFeeSubmit : l10n.adminFeeSettingsEditFeeSubmit,
                loading: state.busy,
                onPressed: _canSave(l10n, fees) ? _save : null,
              ),
            ],
            children: [
              ..._names(l10n, fees),
              ..._choices(l10n),
              if (_error case final error?)
                ManagementCallout(message: _errorText(l10n, error), icon: Icons.error_outline, error: true),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _names(AppLocalizations l10n, List<AdminFeeType> fees) {
    const limit = [CodePointLimitFormatter(kFeeLabelMaxLength)];
    return [
      TextField(
        key: const Key('feeLabelBn'),
        controller: _labelBn,
        inputFormatters: limit,
        decoration: InputDecoration(labelText: l10n.adminFeeSettingsNewFeeLabelBn),
        onChanged: (_) => setState(() {}),
      ),
      TextField(
        key: const Key('feeLabelEn'),
        controller: _labelEn,
        inputFormatters: limit,
        decoration: InputDecoration(labelText: l10n.adminFeeSettingsNewFeeLabelEn),
        onChanged: _onLabelEn,
      ),
      if (_old != null)
        Text('${_draft.key} · ${feeCalculationLabel(l10n, _draft.calculation)}')
      else
        TextField(
          key: const Key('feeKey'),
          controller: _key,
          inputFormatters: [LengthLimitingTextInputFormatter(kFeeKeyMaxLength)],
          decoration: InputDecoration(
            labelText: l10n.adminFeeSettingsNewFeeKey,
            helperText: l10n.adminFeeSettingsNewFeeKeyHint,
            helperMaxLines: 5,
            errorText: _keyProblem(l10n, fees),
            errorMaxLines: 5,
          ),
          onChanged: (_) => setState(() => _isKeyTyped = true),
        ),
    ];
  }

  List<Widget> _choices(AppLocalizations l10n) => [
        if (_old == null) ...[
          KeyedSubtree(
            key: const Key('feeCalcType'),
            child: LabeledDropdown<FeeCalculation>(
              label: l10n.adminFeeSettingsNewFeeCalcType,
              value: _draft.calculation,
              options: [
                for (final kind in FeeCalculation.values)
                  if (kind != FeeCalculation.unknown) (kind, feeCalculationLabel(l10n, kind)),
              ],
              onChanged: (kind) => _change(_draft.copyWith(calculation: kind)),
            ),
          ),
          Text(feeCalculationHint(l10n, _draft.calculation), style: Theme.of(context).textTheme.bodySmall),
        ],
        LabeledDropdown<FeeUnit>(
          label: l10n.adminFeeSettingsFormUnit,
          value: _draft.unit,
          options: [for (final unit in FeeUnit.values) (unit, feeUnitLabel(l10n, unit))],
          onChanged: (unit) => _change(_draft.copyWith(unit: unit)),
        ),
        LabeledDropdown<FeeGroup>(
          label: l10n.adminFeeSettingsNewFeeGroup,
          value: _draft.group,
          options: [for (final group in FeeGroup.values) (group, feeGroupLabel(l10n, group))],
          onChanged: (group) => _change(_draft.copyWith(group: group)),
        ),
        SwitchListTile(
          key: const Key('feeRecurring'),
          contentPadding: EdgeInsets.zero,
          value: _draft.isRecurring,
          title: Text(l10n.adminFeeSettingsNewFeeRecurring),
          onChanged: (isOn) => _change(_draft.copyWith(isRecurring: isOn)),
        ),
        SwitchListTile(
          key: const Key('feePayOnce'),
          contentPadding: EdgeInsets.zero,
          value: _draft.isPayOnce,
          title: Text(l10n.adminFeeSettingsNewFeePayOnce),
          onChanged: (isOn) => _change(_draft.copyWith(isPayOnce: isOn)),
        ),
      ];

  void _change(FeeTypeDraft draft) => setState(() => _draft = draft);
}
