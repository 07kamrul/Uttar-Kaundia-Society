import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../applicant/domain/application_review.dart';
import '../../../applicant/presentation/widgets/correction_banner.dart' show correctionFieldLabel;
import '../../../governance/presentation/list_form_cubit.dart';
import '../../../member/presentation/widgets/member_ui.dart' show NoticeBanner, NoticeTone;
import '../bloc/review_history_cubit.dart';
import 'management_widgets.dart';

/// Every review round of an application, and "send the login again" for a
/// rejected applicant (Angular ApplicationHistoryPanelComponent).
class SubmissionHistoryCard extends StatelessWidget {
  const SubmissionHistoryCard({super.key, required this.resubmissionCount, required this.canResendLogin});

  final int resubmissionCount;
  final bool canResendLogin;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocBuilder<ReviewHistoryCubit, ListFormState<List<ApplicationReview>>>(
      builder: (context, state) => ManagementSectionCard(
        title: loc.applicationAdminHistoryTitle,
        icon: Icons.history,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (resubmissionCount > 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: StatusBadge(
                  kind: StatusKind.pending,
                  label: loc.applicationAdminResubmittedTimes(bnNumber(resubmissionCount, locale: loc.localeName)),
                ),
              ),
            _rounds(context, loc, state),
            if (canResendLogin) _ResendLogin(state: state),
          ],
        ),
      ),
    );
  }

  Widget _rounds(BuildContext context, AppLocalizations loc, ListFormState<List<ApplicationReview>> state) {
    if (state.loadError != null) {
      return InlineError(
        message: loc.applicationAdminHistoryLoadFailed,
        onRetry: context.read<ReviewHistoryCubit>().load,
      );
    }
    final reviews = state.data;
    if (reviews == null) return const SkeletonLoader(lines: 2);
    if (reviews.isEmpty) return ManagementMutedText(loc.applicationTimelineEmpty);
    return Column(children: [for (final r in reviews) _Round(review: r)]);
  }
}

class _Round extends StatelessWidget {
  const _Round({required this.review});

  final ApplicationReview review;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isApproved = review.decision == ReviewDecision.approved;
    final date = review.createdAt;
    final reason = review.reason ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(loc.applicationTimelineRound(bnNumber(review.round, locale: loc.localeName)),
                  style: theme.textTheme.titleSmall),
              StatusBadge(
                kind: isApproved ? StatusKind.approved : StatusKind.rejected,
                label: isApproved ? loc.applicationDecisionApproved : loc.applicationDecisionRejected,
              ),
              if (date != null) Text(bnDate(date, locale: loc.localeName), style: theme.textTheme.bodySmall),
            ],
          ),
          if (reason.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(reason)),
          if (review.correctionFields.isNotEmpty)
            Text(
              review.correctionFields.map((f) => correctionFieldLabel(loc, f)).join(', '),
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _ResendLogin extends StatelessWidget {
  const _ResendLogin({required this.state});

  final ListFormState<List<ApplicationReview>> state;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isFailed = state.actionError != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        AppButton(
          label: state.busy ? loc.applicationAdminResendingLogin : loc.applicationAdminResendLogin,
          icon: Icons.mail_lock_outlined,
          variant: AppButtonVariant.secondary,
          loading: state.busy,
          onPressed: context.read<ReviewHistoryCubit>().resendLogin,
        ),
        if (!state.busy && (isFailed || state.doneCount > 0))
          Semantics(
            liveRegion: true,
            child: NoticeBanner(
              tone: isFailed ? NoticeTone.error : NoticeTone.success,
              message: isFailed ? loc.applicationAdminLoginResendFailed : loc.applicationAdminLoginResent,
              margin: const EdgeInsets.only(top: 8),
            ),
          ),
        const SizedBox(height: 4),
        ManagementMutedText(loc.applicationAdminResendLoginHint),
      ],
    );
  }
}
