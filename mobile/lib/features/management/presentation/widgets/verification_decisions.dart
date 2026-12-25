import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/verification_row.dart';
import '../bloc/verification_queue_cubit.dart';
import '../verification_texts.dart';
import 'management_widgets.dart';
import 'reason_request_dialog.dart';

/// Shortest reason the server takes for a rejection.
const _minReasonLength = 3;

/// Asks before a decision and sends it; shared by the cards and the sheet.
class VerificationDecisions {
  const VerificationDecisions(this.cubit, {this.reasonSuggestions});

  final VerificationQueueCubit cubit;
  final Future<List<String>> Function()? reasonSuggestions;

  Future<bool> confirmApproval(BuildContext context, VerificationRow row) {
    final l10n = AppLocalizations.of(context);
    return confirmDialog(
      context,
      title: l10n.adminPaymentVerificationsDrawerTitle,
      message: verificationSummary(l10n, row),
      confirmLabel: l10n.adminConsoleBulkConfirmYes,
      cancelLabel: l10n.adminConsoleBulkConfirmNo,
    );
  }

  /// True once the payment is rejected; a failure stays in the dialog.
  Future<bool> reject(BuildContext context, VerificationRow row) {
    final l10n = AppLocalizations.of(context);
    return showReasonRequestDialog(
      context,
      title: l10n.adminPaymentVerificationsRejectTitle,
      summary: verificationSummary(l10n, row),
      hint: l10n.adminPaymentVerificationsDrawerReasonRequired,
      label: l10n.adminPaymentVerificationsReason,
      placeholder: l10n.adminPaymentVerificationsReasonPlaceholder,
      confirmLabel: l10n.adminPaymentVerificationsRejectConfirm,
      requiredMessage: l10n.adminPaymentVerificationsDrawerReasonRequired,
      minLength: _minReasonLength,
      suggestions: reasonSuggestions?.call(),
      send: (reason) => cubit.reject(row, reason),
    );
  }
}
