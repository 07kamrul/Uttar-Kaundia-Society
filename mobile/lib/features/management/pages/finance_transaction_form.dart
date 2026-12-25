import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/format/bn_format.dart';
import '../../../core/network/api_error_messages.dart';
import '../../../shared/utils/image_compression.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/payment_method_widgets.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/pages/governance_widgets.dart';
import '../domain/fee_rate_logic.dart' show isoDay;
import '../domain/finance_entities.dart';
import '../domain/finance_rules.dart';
import '../presentation/bloc/bloc_actions.dart';
import '../presentation/bloc/finance_bloc.dart';
import '../presentation/finance_texts.dart';
import '../presentation/widgets/code_point_limit_formatter.dart';
import '../presentation/widgets/date_filter_field.dart';
import '../presentation/widgets/finance_category_field.dart';
import '../presentation/widgets/finance_income_policy.dart';
import '../presentation/widgets/finance_payment_link.dart';
import '../presentation/widgets/management_page_kit.dart';
import '../presentation/widgets/management_widgets.dart';

const _longTextMax = 2000;
const _referenceMax = 64;

typedef ReceiptPicker = Future<PickedProof?> Function();

/// Opens the create / edit form of a ledger entry.
Future<void> showFinanceTransactionForm(
  BuildContext context, {
  required FinanceBloc bloc,
  required bool canAddCategory,
  FinanceTransaction? editing,
  ReceiptPicker? pickReceipt,
}) =>
    showFormSheet<void>(
      context,
      builder: (sheet) => BlocProvider.value(
        value: bloc,
        child: FinanceTransactionForm(
          editing: editing,
          canAddCategory: canAddCategory,
          pickReceipt: pickReceipt ?? () => _pickReceipt(sheet),
        ),
      ),
    );

/// A photo is made smaller before it is sent; a PDF goes as it is.
Future<PickedProof?> _pickReceipt(BuildContext context) async {
  final picked = await pickPaymentProof(context);
  if (picked == null || picked.name.toLowerCase().endsWith('.pdf')) return picked;
  final small = await compressForUpload(File(picked.path));
  return (path: small.path, name: picked.name);
}

class FinanceTransactionForm extends StatefulWidget {
  const FinanceTransactionForm({
    super.key,
    required this.canAddCategory,
    required this.pickReceipt,
    this.editing,
  });

  final FinanceTransaction? editing;
  final bool canAddCategory;
  final ReceiptPicker pickReceipt;

  @override
  State<FinanceTransactionForm> createState() => _FinanceTransactionFormState();
}

class _FinanceTransactionFormState extends State<FinanceTransactionForm> {
  final _form = GlobalKey<FormState>();
  FinanceTransaction? get _old => widget.editing;

  late FinanceType _type = _old?.type ?? FinanceType.income;
  late String _date = _old?.txnDate ?? isoDay(DateTime.now());
  late int? _categoryId = _old?.categoryId;
  late String? _source = _old?.incomeSource;
  late bool _isForeign = _old?.isForeignFunding ?? false;
  late final _amount = _controller(_old == null ? null : financeAmountText(_old!.amount));
  late final _description = _controller(_old?.description);
  late final _reference = _controller(_old?.referenceNo);
  late final _notes = _controller(_old?.internalNotes);
  late final _justification = _controller(_old?.incomeJustification);
  late final _govRef = _controller(_old?.governmentApprovalRef);
  UnlinkedPayment? _payment;
  PickedProof? _receipt;

  /// Set once the entry is stored; a retry then updates it.
  late int? _savedId = _old?.id;
  Object? _error;

  TextEditingController _controller(String? text) => TextEditingController(text: text);

  bool get _isIncome => _type != FinanceType.expense;
  bool get _isOnlyReceiptMissing => _old == null && _savedId != null;

  @override
  void dispose() {
    for (final c in [_amount, _description, _reference, _notes, _justification, _govRef]) {
      c.dispose();
    }
    super.dispose();
  }

  FinanceTransactionInput _input(num amount, FinanceStatus? status) {
    final wasIncome = _old?.type == FinanceType.income;
    return FinanceTransactionInput(
      txnDate: _date,
      type: _type,
      categoryId: _categoryId ?? 0,
      amount: amount,
      description: _description.text.trim(),
      referenceNo: _reference.text.trim(),
      internalNotes: _notes.text.trim(),
      status: status,
      linkedPaymentType: _isIncome ? _payment?.sourceType ?? (wasIncome ? _old?.linkedPaymentType : null) : null,
      linkedPaymentId: _isIncome ? _payment?.sourceId ?? (wasIncome ? _old?.linkedPaymentId : null) : null,
      incomeSource: _isIncome ? _source : null,
      incomeJustification: _isIncome ? _justification.text.trim() : null,
      isForeignFunding: _isIncome && _isForeign,
      governmentApprovalRef: _isIncome && _isForeign ? _govRef.text.trim() : null,
    );
  }

  Future<void> _save([FinanceStatus? status]) async {
    final amount = parseFinanceAmount(_amount.text);
    if (_form.currentState?.validate() != true || amount == null) return;
    final bloc = context.read<FinanceBloc>();
    if (bloc.state.busy) return;
    setState(() => _error = null);
    final isDone = await dispatchForBool(
      bloc,
      (done) => FinanceTransactionSaved(
        input: _input(amount, _savedId == null ? status : null),
        editingId: _savedId,
        attachmentPath: _receipt?.path,
        completer: done,
      ),
    );
    if (!mounted) return;
    if (isDone) return Navigator.of(context).pop();
    setState(() {
      _error = bloc.state.actionError;
      _savedId = bloc.state.unfinishedId ?? _savedId;
    });
  }

  Future<void> _pick() async {
    final picked = await widget.pickReceipt();
    if (picked != null && mounted) setState(() => _receipt = picked);
  }

  void _changeType(FinanceType type) => setState(() {
        _type = type;
        _categoryId = null;
        _payment = null;
      });

  void _choosePayment(UnlinkedPayment? payment) => setState(() {
        _payment = payment;
        if (payment == null) return;
        final member = payment.memberName ?? '';
        _amount.text = financeAmountText(payment.amount);
        _date = payment.paidOn.split('T').first;
        _description.text = member.isEmpty ? payment.detail : '${payment.detail} — $member';
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<FinanceBloc, FinanceState>(
      builder: (context, state) => PopScope(
        canPop: !state.busy,
        child: Form(
          key: _form,
          child: FormSheet(
            icon: Icons.receipt_long_outlined,
            title: _old == null ? l10n.adminFinanceManagementCreateTitle : l10n.adminFinanceManagementEditTitle,
            subtitle: l10n.adminFinanceManagementFormSubtitle,
            actions: _actions(l10n, state),
            children: _fields(l10n, state),
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(AppLocalizations l10n, FinanceState state) => [
        if (_savedId != null)
          AppButton(
            key: const Key('financeSave'),
            label: l10n.commonSave,
            loading: state.busy,
            onPressed: _save,
          )
        else ...[
          AppButton(
            key: const Key('financeSaveDraft'),
            label: l10n.adminFinanceManagementActionsSaveDraft,
            variant: AppButtonVariant.secondary,
            onPressed: state.busy ? null : () => _save(FinanceStatus.draft),
          ),
          AppButton(
            key: const Key('financeSavePending'),
            label: l10n.adminFinanceManagementActionsSavePending,
            loading: state.busy,
            onPressed: () => _save(FinanceStatus.pending),
          ),
        ],
      ];

  List<Widget> _fields(AppLocalizations l10n, FinanceState state) {
    final bloc = context.read<FinanceBloc>();
    return [
      _typeSelector(l10n),
      FieldPair(
        first: DateFilterField(
          label: l10n.adminFinanceManagementFormDate,
          value: _date,
          clearable: false,
          onChanged: (day) => setState(() => _date = day),
        ),
        second: _amountField(l10n),
      ),
      FinanceCategoryField(
        key: ValueKey((_type, _categoryId)),
        bloc: bloc,
        options: _categories(state),
        type: _type,
        value: _categoryId,
        canAdd: widget.canAddCategory,
        onChanged: (id) => setState(() => _categoryId = id),
      ),
      _text(_description, const Key('financeDescription'), l10n.adminFinanceManagementFormDescription,
          max: _longTextMax, required: l10n.adminFinanceManagementErrorsDescriptionRequired),
      if (_isIncome) ...[
        FinanceIncomePolicy(
          sources: state.incomeSources,
          source: _source,
          onSourceChanged: (key) => setState(() => _source = key),
          isForeign: _isForeign,
          onForeignChanged: (isOn) => setState(() => _isForeign = isOn),
          justification: _justification,
          govRef: _govRef,
        ),
        if (_oldLink(l10n) case final link?) Text(link),
        FinancePaymentLink(bloc: bloc, state: state, selected: _payment, onChanged: _choosePayment),
      ],
      SectionHeading(l10n.adminFinanceManagementFormSectionDocs),
      _text(_reference, const Key('financeReference'), l10n.adminFinanceManagementFormReference,
          max: _referenceMax, hint: l10n.adminFinanceManagementFormReferenceAuto),
      _text(_notes, const Key('financeNotes'), l10n.adminFinanceManagementFormInternalNotes,
          max: _longTextMax, hint: l10n.adminFinanceManagementFormInternalNotesHint),
      _receiptPicker(l10n),
      if (_error case final error?) _errorNote(l10n, error),
    ];
  }

  Widget _errorNote(AppLocalizations l10n, Object error) {
    final reason = apiErrorMessage(l10n, error);
    return ManagementCallout(
      message: _isOnlyReceiptMissing ? '${l10n.adminFinanceManagementErrorsAttachmentFailed} $reason' : reason,
      icon: Icons.error_outline,
      error: true,
    );
  }

  /// Active categories of the type, plus a retired one the entry still has.
  List<FinanceCategory> _categories(FinanceState state) {
    final listed = [
      for (final c in state.categories)
        if (c.type == _type && (c.isActive || c.id == _categoryId)) c,
    ];
    final id = _categoryId;
    if (id == null || listed.any((c) => c.id == id)) return listed;
    return [...listed, FinanceCategory(id: id, type: _type, label: _old?.categoryLabel ?? '—', isActive: false)];
  }

  String? _oldLink(AppLocalizations l10n) {
    final source = _old?.linkedPaymentType;
    final id = _old?.linkedPaymentId;
    if (source == null || id == null || _payment != null) return null;
    return l10n.adminFinanceManagementPaymentLinkAlreadyLinked(
        govNumber(context, id), financeSourceLabel(l10n, source));
  }

  Widget _typeSelector(AppLocalizations l10n) => Wrap(
        spacing: 8,
        children: [
          for (final (type, icon) in const [
            (FinanceType.income, Icons.south_west_rounded),
            (FinanceType.expense, Icons.north_east_rounded),
          ])
            ChoiceChip(
              avatar: Icon(icon),
              label: Text(financeTypeLabel(l10n, type)),
              selected: _type == type,
              onSelected: (_) => _type == type ? null : _changeType(type),
            ),
        ],
      );

  Widget _amountField(AppLocalizations l10n) {
    final amount = parseFinanceAmount(_amount.text);
    return TextFormField(
      key: const Key('financeAmount'),
      controller: _amount,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9০-৯.,]'))],
      decoration: InputDecoration(
        labelText: l10n.adminFinanceManagementFormAmount,
        prefixText: '৳ ',
        helperText: amount == null ? null : taka(amount, locale: govLang(context)),
      ),
      validator: (text) =>
          parseFinanceAmount(text ?? '') == null ? l10n.adminFinanceManagementErrorsAmountRequired : null,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _text(TextEditingController controller, Key key, String label,
          {required int max, String? hint, String? required}) =>
      TextFormField(
        key: key,
        controller: controller,
        minLines: 1,
        maxLines: max > _referenceMax ? 3 : 1,
        inputFormatters: [CodePointLimitFormatter(max)],
        decoration: InputDecoration(labelText: label, helperText: hint, helperMaxLines: 3),
        validator: required == null ? null : (text) => (text ?? '').trim().isEmpty ? required : null,
      );

  Widget _receiptPicker(AppLocalizations l10n) => OutlinedButton.icon(
        key: const Key('financeReceipt'),
        icon: Icon(_receipt == null ? Icons.attach_file : Icons.check_circle_outline),
        label: Text(_receipt?.name ?? l10n.adminFinanceManagementFormAttachment,
            maxLines: 2, overflow: TextOverflow.ellipsis),
        onPressed: _pick,
      );
}
