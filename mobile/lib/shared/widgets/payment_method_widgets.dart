import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/config/app_config.dart';
import '../../core/payments/payment_account.dart';
import '../../core/theme/app_theme.dart';
import '../../features/registration/domain/registration_form.dart' show PaymentMethod, PaymentMethodX;
import '../../l10n/app_localizations.dart';
import 'widgets.dart' show InlineError;

/// Payment UI shared by the registration payment step (Batch 1) and the member
/// pay flow (Batch 2): method cards, the society's accounts to pick from,
/// the reference label by method, the abroad note and the proof picker.

/// Mobile-banking methods offered as cards when the society has such an account.
const _mobileBankingMethods = [PaymentMethod.bkash, PaymentMethod.nagad, PaymentMethod.rocket];

/// Cash always; bank and each mobile-banking service only while the society has
/// an active account for it (Angular topLevelMethods + provider row).
List<PaymentMethod> availablePaymentMethods(List<PaymentAccount> accounts, {bool cashAllowed = true}) {
  bool has(PaymentMethod m) => accounts.any((a) => a.method == m.canonicalKey);
  return [
    if (cashAllowed) PaymentMethod.cash,
    if (has(PaymentMethod.bank)) PaymentMethod.bank,
    for (final m in _mobileBankingMethods)
      if (has(m)) m,
  ];
}

List<PaymentAccount> accountsFor(PaymentMethod? method, List<PaymentAccount> accounts) =>
    [for (final a in accounts) if (a.method == method?.canonicalKey) a];

/// Preselected account for a newly chosen method; null when it has none (cash).
int? firstAccountId(PaymentMethod method, List<PaymentAccount> accounts) =>
    accountsFor(method, accounts).firstOrNull?.id;

String paymentMethodLabel(AppLocalizations l10n, PaymentMethod m) => switch (m) {
      PaymentMethod.cash => l10n.regPayCash,
      PaymentMethod.bkash => l10n.regPayBkash,
      PaymentMethod.nagad => l10n.regPayNagad,
      PaymentMethod.rocket => l10n.regPayRocket,
      PaymentMethod.bank => l10n.regPayBank,
      PaymentMethod.other => l10n.regPayOther,
      PaymentMethod.mfs => l10n.regPayBkash,
      PaymentMethod.unknown => '',
    };

/// The server also stores plain "mfs"; anything it does not name stays as sent.
String storedMethodLabel(AppLocalizations l10n, String method) {
  if (method == 'mfs') return l10n.registrationSimplifiedPaymentMethodsMfs;
  final label = paymentMethodLabel(l10n, PaymentMethodX.fromApi(method));
  return label.isEmpty ? method : label;
}

/// "ট্রানজেকশন আইডি (TrxID)" for mobile banking, "রসিদ নম্বর" otherwise.
String paymentReferenceLabel(AppLocalizations l10n, PaymentMethod m) =>
    m.usesTransactionId ? l10n.regPayRefTrx : l10n.regPayRefReceipt;

IconData paymentMethodIcon(PaymentMethod m) => switch (m) {
      PaymentMethod.cash => Icons.payments_outlined,
      PaymentMethod.bank => Icons.account_balance_outlined,
      PaymentMethod.other => Icons.more_horiz,
      _ => Icons.phone_android_outlined,
    };

/// Copies [text] and shows a short "কপি হয়েছে" confirmation.
Future<void> copyToClipboardWithToast(BuildContext context, String text) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final copied = AppLocalizations.of(context).regPayCopied;
  await Clipboard.setData(ClipboardData(text: text));
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(copied), duration: const Duration(seconds: 2)));
}

/// Tappable method cards. [selected] may be null (nothing chosen yet).
class PaymentMethodCards extends StatelessWidget {
  const PaymentMethodCards({super.key, required this.methods, required this.selected, required this.onSelected});

  final List<PaymentMethod> methods;

  final PaymentMethod? selected;
  final ValueChanged<PaymentMethod> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return LayoutBuilder(
      key: const Key('paymentMethodCards'),
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 480 ? 3 : 2;
        final width = (constraints.maxWidth - 8 * (columns - 1)) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in methods)
              SizedBox(
                width: width,
                child: Semantics(
                  inMutuallyExclusiveGroup: true,
                  checked: selected == m,
                  button: true,
                  label: paymentMethodLabel(l10n, m),
                  excludeSemantics: true,
                  child: InkWell(
                    key: Key('payMethod_${m.canonicalKey}'),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () => onSelected(m),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 56),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected == m ? theme.colorScheme.primaryContainer : theme.colorScheme.surface,
                        border: Border.all(
                          color: selected == m ? theme.colorScheme.primary : theme.colorScheme.outline,
                          width: selected == m ? 2 : 1.5,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Row(
                        children: [
                          Icon(paymentMethodIcon(m), color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              paymentMethodLabel(l10n, m),
                              style: theme.textTheme.titleSmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (selected == m) Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Method cards plus the society's active accounts for the chosen method. The
/// payer picks which account received the money (Angular PaymentMethodPicker).
class PaymentMethodPicker extends StatelessWidget {
  const PaymentMethodPicker({
    super.key,
    required this.method,
    required this.accounts,
    required this.selectedAccountId,
    required this.onMethodSelected,
    required this.onAccountSelected,
    this.loadFailed = false,
    this.cashAllowed = true,
    this.onRetry,
  });

  final PaymentMethod? method;
  final List<PaymentAccount> accounts;
  final int? selectedAccountId;
  final ValueChanged<PaymentMethod> onMethodSelected;
  final ValueChanged<int> onAccountSelected;
  final bool loadFailed;
  final bool cashAllowed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (loadFailed) return InlineError(message: l10n.paymentAccountsLoadFailed, onRetry: onRetry);
    final options = accountsFor(method, accounts);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaymentMethodCards(
          methods: availablePaymentMethods(accounts, cashAllowed: cashAllowed),
          selected: method,
          onSelected: onMethodSelected,
        ),
        if (accounts.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l10n.registrationSimplifiedPaymentNoAccountsNote),
          ),
        if (options.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(l10n.regPayAccountTitle, style: Theme.of(context).textTheme.labelLarge),
          for (final account in options)
            PaymentAccountTile(
              account: account,
              selected: account.id == selectedAccountId,
              onSelected: () => onAccountSelected(account.id),
            ),
        ],
      ],
    );
  }
}

/// One society account: details to pay with, a copy button and a radio mark.
class PaymentAccountTile extends StatelessWidget {
  const PaymentAccountTile({super.key, required this.account, required this.selected, required this.onSelected});

  static const double _qrSize = 160;

  final PaymentAccount account;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bank = [account.bankName, account.branchName].where((t) => t.isNotEmpty).join(', ');
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: Material(
          color: selected ? scheme.primaryContainer : scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(color: selected ? scheme.primary : scheme.outline, width: selected ? 2 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('payAccount_${account.id}'),
            onTap: onSelected,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2, right: 12),
                    child: Icon(
                      selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: selected ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(account.label, style: theme.textTheme.titleSmall),
                        if (bank.isNotEmpty) Text(bank),
                        if (account.accountName.isNotEmpty)
                          _CopyRow(label: l10n.regPayAccountName, value: account.accountName, copyable: false),
                        if (account.number.isNotEmpty) _CopyRow(label: l10n.regPayAccountNumber, value: account.number),
                        if (account.routingNumber.isNotEmpty)
                          _CopyRow(label: l10n.registrationPaymentRoutingNumberLabel, value: account.routingNumber),
                        if (account.instructions.isNotEmpty) Text(account.instructions),
                        if (account.qrImagePath.isNotEmpty)
                          Image.network(
                            AppConfig.fileUrl(account.qrImagePath),
                            height: _qrSize,
                            alignment: Alignment.centerLeft,
                            semanticLabel: l10n.regPayAccountQr,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({required this.label, required this.value, this.copyable = true});

  final String label;
  final String value;
  final bool copyable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodySmall),
                Text(value, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        ),
        if (copyable)
          TextButton.icon(
            key: Key('copy_$value'),
            icon: const Icon(Icons.copy_rounded, size: 18),
            onPressed: () => copyToClipboardWithToast(context, value),
            label: Text(l10n.regPayCopy),
          )
        else
          const SizedBox(height: 48),
      ],
    );
  }
}

/// "If you live abroad a relative can pay for you" hint.
class AbroadPaymentNote extends StatelessWidget {
  const AbroadPaymentNote({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      key: const Key('abroadPaymentNote'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.public, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(AppLocalizations.of(context).regPayAbroadNote, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// A picked proof file: path on disk plus display name.
typedef PickedProof = ({String path, String name});

/// Asks camera vs gallery/file, then picks. Null when cancelled.
Future<PickedProof?> pickPaymentProof(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final source = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.photo_camera_outlined),
          title: Text(l10n.regPickCamera),
          onTap: () => Navigator.of(sheet).pop('camera'),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: Text(l10n.regPickFile),
          onTap: () => Navigator.of(sheet).pop('file'),
        ),
      ],
    ),
  );
  if (source == null) return null;
  if (source == 'camera') {
    final shot = await ImagePicker().pickImage(source: ImageSource.camera);
    return shot == null ? null : (path: shot.path, name: shot.name);
  }
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
  );
  final file = result?.files.singleOrNull;
  return file?.path == null ? null : (path: file!.path!, name: file.name);
}
