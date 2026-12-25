import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../../member/presentation/widgets/member_ui.dart';
import '../bloc/verification_queue_cubit.dart';
import '../verification_texts.dart';
import 'management_widgets.dart';

/// "৩টি নির্বাচিত · মোট ৳ ১,৫০০" with clear and approve; approving asks with
/// the same figures first.
class VerificationBulkBar extends StatelessWidget {
  const VerificationBulkBar({super.key, required this.cubit, required this.state});

  final VerificationQueueCubit cubit;
  final VerificationQueueState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final count = govNumber(context, state.selection.length);
    final total = taka(state.selectedTotal, locale: govLang(context));
    return Material(
      elevation: 8,
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                l10n.bulkSelectedBar(count, total),
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              AppButton(
                key: const Key('verificationClearSelection'),
                label: l10n.adminPaymentVerificationsClearSelection,
                variant: AppButtonVariant.ghost,
                onPressed: state.isDeciding ? null : cubit.clearSelection,
              ),
              AppButton(
                label: l10n.bulkApproveAction,
                icon: Icons.done_all,
                loading: state.bulkBusy,
                onPressed: state.isDeciding ? null : () => _approve(context, l10n.bulkConfirmTitle(count, total)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _approve(BuildContext context, String question) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(question),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(dialog).pop(true), child: Text(l10n.bulkConfirmYes)),
        ],
      ),
    );
    if (confirmed ?? false) await cubit.bulkApprove();
  }
}

/// What came of the last bulk approve.
class VerificationBulkNotice extends StatelessWidget {
  const VerificationBulkNotice({super.key, required this.notice});

  final BulkNotice notice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (String text, bool isError) = switch (notice) {
      BulkFinished(:final result) => (bulkResultText(l10n, result), result.failed.isNotEmpty),
      BulkListChanged() => (l10n.bulkStale, true),
      BulkFailed(:final error) => (apiErrorMessage(l10n, error), true),
    };
    return Gutter(
      vertical: 6,
      child: Semantics(
        liveRegion: true,
        child: ManagementCallout(
          message: text,
          icon: isError ? Icons.info_outline : Icons.check_circle_outline,
          error: isError,
        ),
      ),
    );
  }
}
