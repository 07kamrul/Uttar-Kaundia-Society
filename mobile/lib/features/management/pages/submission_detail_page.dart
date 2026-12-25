import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/enums/enums.dart';
import '../../../core/feature_flags/feature_flag.dart';
import '../../../core/feature_flags/feature_flag_builder.dart' show flagEnabled;
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../registration/data/config_list_repository.dart';
import '../data/admin_repository.dart';
import '../domain/admin_entities.dart';
import '../presentation/bloc/review_history_cubit.dart';
import '../presentation/bloc/submission_detail_bloc.dart';
import '../presentation/widgets/management_widgets.dart';
import '../presentation/widgets/submission_detail_widgets.dart';
import '../presentation/widgets/submission_history_card.dart';
import '../presentation/widgets/submission_review_bar.dart';
import 'membership_applications_view.dart' show kApplicationRejectReasonCategory, kApplicationRejectReasonFallback;
import 'submissions_list_page.dart';

/// Full submission review (Angular submission-detail): every section of the
/// application, attachment previews, and approve/reject in review mode.
class SubmissionDetailPage extends StatelessWidget {
  final String? id;
  final String? propertyId;
  final String? returnUrl;

  /// Injected in tests; defaults to the app ApiClient.
  final AdminRepository? repository;

  /// Ready-made reasons; defaults to the committee's own list (admin_console).
  final Future<List<String>> Function()? reasonSuggestions;

  const SubmissionDetailPage(
      {super.key, this.id, this.propertyId, this.returnUrl, this.repository, this.reasonSuggestions});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final id =
        this.id ?? (ModalRoute.of(context)?.settings.arguments as String?);
    if (id == null) {
      return EmptyState(
          message: loc.commonNoData, icon: Icons.assignment_late_outlined);
    }
    final repository = this.repository ?? AdminRepository(apiClient: sl<ApiClient>());
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => SubmissionDetailBloc(repository: repository, id: id)
            ..add(const SubmissionDetailLoadRequested()),
        ),
        BlocProvider(create: (_) => ReviewHistoryCubit(repository, id)..load()),
      ],
      // A decision adds a review round.
      child: BlocListener<SubmissionDetailBloc, SubmissionDetailState>(
        listenWhen: (before, now) =>
            before.submission != null && before.submission?.status != now.submission?.status,
        listener: (context, _) => context.read<ReviewHistoryCubit>().load(),
        child: _SubmissionDetailView(reasonSuggestions: reasonSuggestions ?? _configuredReasons),
      ),
    );
  }

  static Future<List<String>> _configuredReasons() async => flagEnabled(FeatureFlag.adminConsole)
      ? await ConfigListRepository(apiClient: sl<ApiClient>())
          .getValues(kApplicationRejectReasonCategory, kApplicationRejectReasonFallback)
      : const [];
}

class _SubmissionDetailView extends StatelessWidget {
  const _SubmissionDetailView({required this.reasonSuggestions});

  final Future<List<String>> Function() reasonSuggestions;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocConsumer<SubmissionDetailBloc, SubmissionDetailState>(
      listener: _onChange,
      builder: (context, state) {
        final bloc = context.read<SubmissionDetailBloc>();
        if (state.loading) {
          return const SkeletonLoader(lines: 8, height: 88);
        }
        if (state.error != null) {
          return InlineError(
              message: loc.adminSubmissionDetailErrorsLoadFailed,
              onRetry: () => bloc.add(const SubmissionDetailLoadRequested()));
        }
        final s = state.submission;
        if (s == null) {
          return EmptyState(
              message: loc.commonNoData, icon: Icons.assignment_late_outlined);
        }
        final body = PageBody(
          onRefresh: () => reloadAndWait(
              bloc, const SubmissionDetailLoadRequested(), whileLoading: (st) => st.loading),
          children: _content(context, loc, bloc, state, s),
        );
        if (s.status != SubmissionStatus.pending) return body;
        return Column(
          children: [
            Expanded(child: body),
            SubmissionReviewBar(
                bloc: bloc, busy: state.busy, submission: s, reasonSuggestions: reasonSuggestions),
          ],
        );
      },
    );
  }

  void _onChange(BuildContext context, SubmissionDetailState state) {
    final error = state.actionError;
    if (error == null) return;
    final message = error == rejectEmailFailed
        ? AppLocalizations.of(context).adminSubmissionDetailErrorsRejectEmailFailed
        : describeApiError(context, error);
    showAppToast(context, message, error: true);
  }

  List<Widget> _content(BuildContext context, AppLocalizations loc,
      SubmissionDetailBloc bloc, SubmissionDetailState state,
      SubmissionDetail s) {
    final rejection = s.rejectionReason;
    return [
      PageHeader(
        icon: Icons.assignment_ind_outlined,
        title: loc.adminSubmissionDetailTitle,
        subtitle: s.fullName,
        actions: [
          StatusBadge(
            kind: submissionStatusKind(s.status),
            label: statusLabel(loc, s.status),
          ),
          if (s.needsDag) const NeedsDagBadge(),
        ],
      ),
      DetailSectionsPadding(
        child: ManagementTwoPane(
          primary: [
            if (s.status == SubmissionStatus.rejected && s.isNotificationFailed)
              _ResendNotice(bloc: bloc, busy: state.busy),
            if (rejection != null && rejection.isNotEmpty)
              ManagementSectionCard(
                title: loc.adminSubmissionDetailFieldsRejectionReason,
                icon: Icons.block_outlined,
                child: Text(rejection),
              ),
            SubmissionPersonalCard(submission: s),
            SubmissionAddressCard(submission: s),
            SubmissionEmergencyCard(submission: s),
            SubmissionPaymentCard(submission: s),
          ],
          secondary: [
            SubmissionAttachmentsCard(
              submission: s,
              busy: state.busy,
              onReplace: (kind, path) => bloc
                  .add(SubmissionDetailAttachmentReplaceRequested(kind, path)),
              onUploadMemberPhoto: (path) =>
                  bloc.add(SubmissionDetailPhotoUploadRequested(path)),
            ),
            SubmissionPropertiesCard(
              submission: s,
              busy: state.busy,
              onReplaceDocument: (docId, path) => bloc
                  .add(SubmissionDetailDocumentReplaceRequested(docId, path)),
              onFillDag: (propertyId, cs, rs) => bloc.add(
                  SubmissionDetailDagFillRequested(propertyId,
                      dagNoCs: cs, dagNoRs: rs)),
            ),
            SubmissionNomineesCard(submission: s),
            SubmissionHistoryCard(
              resubmissionCount: s.resubmissionCount,
              canResendLogin: s.canResendLogin,
            ),
          ],
        ),
      ),
    ];
  }
}

/// Rejected, but the applicant email failed: offer a resend.
class _ResendNotice extends StatelessWidget {
  const _ResendNotice({required this.bloc, required this.busy});

  final SubmissionDetailBloc bloc;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ManagementCallout(
        message: loc.adminSubmissionDetailNotNotified,
        icon: Icons.mark_email_unread_outlined,
        error: true,
        action: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: AppButton(
            label: loc.adminSubmissionDetailResendButton,
            icon: Icons.send_outlined,
            variant: AppButtonVariant.secondary,
            loading: busy,
            onPressed: () =>
                bloc.add(const SubmissionDetailResendNotificationRequested()),
          ),
        ),
      ),
    );
  }
}
