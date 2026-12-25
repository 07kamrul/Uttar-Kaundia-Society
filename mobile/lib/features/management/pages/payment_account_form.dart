import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_config.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/file_utils.dart';
import '../../../shared/utils/image_compression.dart';
import '../../../shared/widgets/payment_method_widgets.dart' show PickedProof;
import '../../../shared/widgets/tap_to_load_image.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/pages/governance_widgets.dart';
import '../../governance/presentation/list_form_cubit.dart';
import '../../member/presentation/widgets/member_ui.dart';
import '../domain/payment_account_admin_entities.dart';
import '../presentation/bloc/payment_accounts_cubit.dart';
import '../presentation/payment_account_texts.dart';
import '../presentation/widgets/management_page_kit.dart';

typedef QrImagePicker = Future<PickedProof?> Function();

/// Lets the admin choose a picture. The server stores JPG and PNG only.
Future<PickedProof?> pickQrImage() async {
  final result = await FilePicker.platform
      .pickFiles(type: FileType.custom, allowedExtensions: ['jpg', 'jpeg', 'png']);
  final file = result?.files.singleOrNull;
  final path = file?.path;
  if (file == null || path == null) return null;
  final small = await compressForUpload(File(path));
  return (path: small.path, name: file.name);
}

/// Opens the create / edit form and confirms the result with a short message.
Future<void> showPaymentAccountForm(
  BuildContext context, {
  AdminPaymentAccount? editing,
  QrImagePicker? pickImage,
}) async {
  final l10n = AppLocalizations.of(context);
  final cubit = context.read<PaymentAccountsCubit>()..clearActionError();
  final result = await showFormSheet<PaymentAccountSaveResult>(
    context,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: _PaymentAccountForm(editing: editing, pickImage: pickImage ?? pickQrImage),
    ),
  );
  if (result == null || !context.mounted) return;
  final qrLost = result == PaymentAccountSaveResult.savedWithoutQr;
  showAppToast(context, qrLost ? l10n.paymentAccountsFormQrNotKept : l10n.adminHelplineSaved, error: qrLost);
}

class _PaymentAccountForm extends StatefulWidget {
  const _PaymentAccountForm({required this.editing, required this.pickImage});

  final AdminPaymentAccount? editing;
  final QrImagePicker pickImage;

  @override
  State<_PaymentAccountForm> createState() => _PaymentAccountFormState();
}

class _PaymentAccountFormState extends State<_PaymentAccountForm> {
  final _form = GlobalKey<FormState>();
  late final AdminPaymentAccount? _old = widget.editing;
  late final _label = TextEditingController(text: _old?.label);
  late final _bankName = TextEditingController(text: _old?.bankName);
  late final _branchName = TextEditingController(text: _old?.branchName);
  late final _accountName = TextEditingController(text: _old?.accountName);
  late final _accountNumber = TextEditingController(text: _old?.accountNumber);
  late final _routingNumber = TextEditingController(text: _old?.routingNumber);
  late final _mfsNumber = TextEditingController(text: _old?.mfsNumber);
  late final _accountHolder = TextEditingController(text: _old?.accountHolder);
  late final _instructions = TextEditingController(text: _old?.instructions);
  late PaymentAccountType _type = _old?.type ?? PaymentAccountType.bank;
  late MfsProvider _provider = _old?.provider ?? MfsProvider.bkash;
  late MfsAccountKind _kind = _old?.accountKind ?? MfsAccountKind.personal;
  AttachedFile? _qr;
  Object? _qrError;

  @override
  void dispose() {
    for (final c in [
      _label, _bankName, _branchName, _accountName, _accountNumber, _routingNumber,
      _mfsNumber, _accountHolder, _instructions,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  PaymentAccountInput get _input => PaymentAccountInput(
        type: _type,
        label: _label.text,
        bankName: _bankName.text,
        branchName: _branchName.text,
        accountName: _accountName.text,
        accountNumber: _accountNumber.text,
        routingNumber: _routingNumber.text,
        provider: _provider,
        mfsNumber: _mfsNumber.text,
        accountKind: _kind,
        accountHolder: _accountHolder.text,
        instructions: _instructions.text,
      );

  Future<void> _save() async {
    if (_form.currentState?.validate() != true) return;
    final navigator = Navigator.of(context);
    final cubit = context.read<PaymentAccountsCubit>();
    final qr = _qr;
    final result =
        await cubit.save(_input, editing: _old, qrImage: qr == null ? null : () => toMultipart(qr));
    if (result != PaymentAccountSaveResult.failed && mounted) navigator.pop(result);
  }

  Future<void> _pickQr() async {
    final picked = await widget.pickImage();
    if (picked == null) return;
    AttachedFile? file;
    Object? error;
    try {
      file = await prepareAnyFile(picked.path, picked.name);
    } on FileTooLargeError catch (e) {
      error = e;
    }
    if (!mounted) return;
    setState(() {
      _qr = file ?? _qr;
      _qrError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<PaymentAccountsCubit, ListFormState<PaymentAccountsData>>(
      builder: (context, state) => PopScope(
        canPop: !state.busy,
        child: Form(
          key: _form,
          child: FormSheet(
            icon: Icons.account_balance_wallet_outlined,
            title: _old == null ? l10n.paymentAccountsFormCreateTitle : l10n.paymentAccountsFormEditTitle,
            actions: [
              AppButton(
                label: l10n.commonCancel,
                variant: AppButtonVariant.secondary,
                onPressed: state.busy ? null : () => Navigator.of(context).pop(),
              ),
              AppButton(
                key: const Key('saveAccount'),
                label: l10n.commonSave,
                loading: state.busy,
                onPressed: _save,
              ),
            ],
            children: [
              _typeSection(l10n),
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _fields(l10n)),
              _qrSection(l10n),
              if (state.actionError != null)
                NoticeBanner(
                  tone: NoticeTone.error,
                  margin: EdgeInsets.zero,
                  message: paymentAccountErrorMessage(l10n, state.actionError!),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeSection(AppLocalizations l10n) {
    final labels = {
      PaymentAccountType.bank: l10n.paymentAccountsTypeTabsBank,
      PaymentAccountType.mfs: l10n.paymentAccountsTypeTabsMfs,
    };
    // The server never changes the type of an existing account.
    if (_old != null) return DetailRow(label: l10n.paymentAccountsFormType, value: labels[_type] ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.paymentAccountsFormType, style: Theme.of(context).textTheme.labelLarge),
        Wrap(
          spacing: 8,
          children: [
            for (final type in PaymentAccountType.values)
              ChoiceChip(
                key: Key('accountFormType_${type.name}'),
                label: Text(labels[type] ?? ''),
                selected: type == _type,
                onSelected: (_) => setState(() => _type = type),
              ),
          ],
        ),
      ],
    );
  }

  List<Widget> _fields(AppLocalizations l10n) => [
        _text('label', _label, l10n.paymentAccountsFormLabel, field: PaymentAccountField.label),
        ..._type == PaymentAccountType.bank ? _bankFields(l10n) : _mfsFields(l10n),
        _text('instructions', _instructions, l10n.paymentAccountsFormInstructions, lines: 2, maxLength: 500),
      ];

  List<Widget> _bankFields(AppLocalizations l10n) => [
        _text('bankName', _bankName, l10n.paymentAccountsFormBankName, field: PaymentAccountField.bankName),
        _text('branchName', _branchName, l10n.paymentAccountsFormBranchName, field: PaymentAccountField.branchName),
        _text('accountName', _accountName, l10n.paymentAccountsFormAccountName, field: PaymentAccountField.accountName),
        _text('accountNumber', _accountNumber, l10n.paymentAccountsFormAccountNumber,
            field: PaymentAccountField.accountNumber, keyboard: TextInputType.number, maxLength: 32),
        _text('routingNumber', _routingNumber, l10n.paymentAccountsFormRoutingNumber,
            field: PaymentAccountField.routingNumber, keyboard: TextInputType.number, maxLength: 16),
      ];

  List<Widget> _mfsFields(AppLocalizations l10n) => [
        LabeledDropdown<MfsProvider>(
          label: l10n.paymentAccountsFormProvider,
          value: _provider,
          options: [for (final p in MfsProvider.values) (p, mfsProviderLabel(l10n, p))],
          onChanged: (p) => setState(() => _provider = p ?? _provider),
        ),
        const SizedBox(height: 12),
        _text('mfsNumber', _mfsNumber, l10n.paymentAccountsFormMfsNumber,
            field: PaymentAccountField.mfsNumber, keyboard: TextInputType.phone, maxLength: 24),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(l10n.paymentAccountsFormMfsNumberHint, style: Theme.of(context).textTheme.bodySmall),
        ),
        LabeledDropdown<MfsAccountKind>(
          label: l10n.paymentAccountsFormAccountKind,
          value: _kind,
          options: [for (final k in MfsAccountKind.values) (k, mfsAccountKindLabel(l10n, k))],
          onChanged: (k) => setState(() => _kind = k ?? _kind),
        ),
        const SizedBox(height: 12),
        _text('accountHolder', _accountHolder, l10n.paymentAccountsFormAccountHolder),
      ];

  Widget _text(
    String name,
    TextEditingController controller,
    String label, {
    PaymentAccountField? field,
    TextInputType? keyboard,
    int lines = 1,
    int maxLength = 120,
  }) =>
      GovField(
        key: Key('accountField_$name'),
        controller: controller,
        label: field == null ? label : '$label *',
        required: field != null,
        lines: lines,
        keyboardType: keyboard,
        maxLength: maxLength,
        validator: field == null ? null : (_) => _problemText(field),
      );

  String? _problemText(PaymentAccountField field) {
    final problem = _input.problems[field];
    return problem == null ? null : paymentAccountProblemText(AppLocalizations.of(context), field, problem);
  }

  Widget _qrSection(AppLocalizations l10n) {
    final saved = _old?.qrImagePath ?? '';
    final picked = _qr;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(l10n.paymentAccountsFormQrImage, style: Theme.of(context).textTheme.labelLarge),
        if (picked != null)
          Image.file(File(picked.path), height: 140, errorBuilder: (_, __, ___) => const SizedBox.shrink())
        else if (saved.isNotEmpty)
          TapToLoadImage(
            builder: () => Image.network(
              AppConfig.fileUrl(saved),
              height: 140,
              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 40),
            ),
          ),
        if (picked != null) Text(picked.fileName),
        if (_qrError != null)
          Text(
            paymentAccountErrorMessage(l10n, _qrError!),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        AppButton(
          key: const Key('pickQr'),
          label: l10n.regPickFile,
          icon: Icons.qr_code_2,
          variant: AppButtonVariant.secondary,
          onPressed: _pickQr,
        ),
      ],
    );
  }
}
