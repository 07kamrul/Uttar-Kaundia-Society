import 'package:flutter/widgets.dart';

import '../../../core/enums/enums.dart';
import '../../../core/format/bn_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../governance/pages/governance_widgets.dart';
import '../domain/bulk_entities.dart';
import '../domain/verification_row.dart';
import '../pages/installments_management_page.dart' show monthLabelOf;
import 'payment_method_text.dart';

/// Texts of the payment verification page.

String verificationKindText(AppLocalizations l10n, VerificationKind kind) => switch (kind) {
      VerificationKind.installment => l10n.adminPaymentVerificationsKindInstallment,
      VerificationKind.costShare => l10n.adminPaymentVerificationsKindCostShare,
      VerificationKind.otherFee => l10n.adminPaymentVerificationsKindOtherFee,
    };

String verificationStatusText(AppLocalizations l10n, SubmissionStatus status) => switch (status) {
      SubmissionStatus.pending => l10n.commonStatusPending,
      SubmissionStatus.approved => l10n.commonStatusApproved,
      SubmissionStatus.rejected => l10n.commonStatusRejected,
      SubmissionStatus.unknown => l10n.adminPaymentVerificationsMethodsOther,
    };

/// "সেপ্টেম্বর ২০২৬", the title of the cost, or the fee.
String verificationItemText(AppLocalizations l10n, VerificationItem item) {
  final month = item.month;
  if (month == null) return item.label ?? l10n.adminPaymentVerificationsCostTitle;
  return '${monthLabelOf(l10n, month)} ${bnNumber(item.year ?? '', locale: l10n.localeName)}';
}

String verificationHeadline(AppLocalizations l10n, VerificationRow row) =>
    [for (final item in row.items) verificationItemText(l10n, item)].join(', ');

String verificationMember(VerificationRow row) => [row.memberName ?? '—', if (row.memberDisplayId case final id?) id].join(' · ');

/// The day a payment was sent in, on the reader's calendar.
String verificationSubmittedOn(BuildContext context, VerificationRow row) {
  final sent = DateTime.tryParse(row.submittedAt ?? '');
  return sent == null ? '—' : bnDate(sent.toLocal(), locale: govLang(context));
}

/// What a decision is about: member, exact amount, method and TrxID.
String verificationSummary(AppLocalizations l10n, VerificationRow row) => [
      verificationMember(row),
      [
        taka(row.amount, locale: l10n.localeName),
        paymentMethodText(l10n, row.method),
        if (row.transactionRef.isNotEmpty) row.transactionRef,
      ].join(' · '),
      if (row.accountSnapshot case final account?) account,
    ].join('\n');

/// "২টি অনুমোদিত, ১টি হয়নি — কারণ: …"
String bulkResultText(AppLocalizations l10n, BulkApproveResult result) {
  final ok = bnNumber(result.approvedCount, locale: l10n.localeName);
  if (result.failed.isEmpty) return l10n.bulkResultAllOk(ok);
  final reasons = {for (final f in result.failed) _bulkFailText(l10n, f.code)}.join(', ');
  return l10n.bulkResultPartial(ok, bnNumber(result.failed.length, locale: l10n.localeName), reasons);
}

String _bulkFailText(AppLocalizations l10n, String code) => switch (code) {
      'NO_LONGER_DUE' => l10n.bulkFailNoLongerDue,
      'ALREADY_REVIEWED' => l10n.bulkFailAlreadyReviewed,
      'AMOUNT_EXCEEDS_REMAINING' => l10n.apiErrorAmountExceedsRemaining,
      'NOT_FOUND' => l10n.bulkFailNotFound,
      _ => l10n.bulkFailOther,
    };
