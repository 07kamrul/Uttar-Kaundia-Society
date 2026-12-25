import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../domain/verification_row.dart';
import '../payment_method_text.dart';
import '../verification_texts.dart';
import 'management_widgets.dart';

/// Everything the admin compares with the account statement.
class VerificationFacts extends StatelessWidget {
  const VerificationFacts({super.key, required this.row});

  final VerificationRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          taka(row.amount, locale: govLang(context)),
          style: theme.textTheme.titleLarge
              ?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700),
        ),
        InfoRow(label: l10n.adminPaymentVerificationsMethod, value: paymentMethodText(l10n, row.method)),
        if (row.accountSnapshot case final account?)
          InfoRow(label: l10n.adminPaymentVerificationsAccount, value: account),
        InfoRow(label: l10n.adminPaymentVerificationsTrxId, value: '', valueWidget: _trxId(context)),
        InfoRow(label: l10n.adminPaymentVerificationsPaidOn, value: govDate(context, row.paidOn)),
        InfoRow(label: l10n.adminPaymentVerificationsSubmittedOn, value: verificationSubmittedOn(context, row)),
        if (row.remaining case final remaining?)
          InfoRow(
            label: l10n.adminPaymentVerificationsRemaining,
            value: taka(remaining, locale: govLang(context)),
          ),
        if (row.senderAccount case final sender?)
          InfoRow(label: l10n.adminPaymentVerificationsSender, value: sender),
      ],
    );
  }

  Widget _trxId(BuildContext context) {
    if (row.transactionRef.isEmpty) return const Text('—');
    return Row(
      children: [
        Expanded(child: Text(row.transactionRef, style: Theme.of(context).textTheme.bodyMedium)),
        IconButton(
          key: Key('copyTrx_${row.key}'),
          tooltip: AppLocalizations.of(context).adminPaymentVerificationsCopyTrx,
          icon: const Icon(Icons.copy_outlined, size: 20),
          onPressed: () => _copy(context),
        ),
      ],
    );
  }

  Future<void> _copy(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      await Clipboard.setData(ClipboardData(text: row.transactionRef));
      if (context.mounted) showAppToast(context, l10n.adminPaymentVerificationsCopied);
    } on PlatformException {
      if (context.mounted) showAppToast(context, l10n.adminPaymentVerificationsCopyFailed, error: true);
    }
  }
}

/// The reason a payment was turned down.
class VerificationRejection extends StatelessWidget {
  const VerificationRejection({super.key, required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: ManagementCallout(
          message: '${AppLocalizations.of(context).memberPayDuesRejectedReason}: $reason',
          icon: Icons.block_outlined,
          error: true,
        ),
      );
}
