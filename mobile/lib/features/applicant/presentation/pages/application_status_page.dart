import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/format/bn_format.dart';
import '../../../../core/helpline/helpline_repository.dart';
import '../../../../core/layout/responsive.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/router/guards.dart' show applicantChangePassword;
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../auth/sign_out.dart';
import '../../../governance/presentation/list_form_cubit.dart';
import '../../../member/presentation/widgets/member_ui.dart' show NoticeBanner, NoticeTone;
import '../../data/applicant_repository.dart';
import '../../domain/applicant_application.dart';
import '../application_cubit.dart';
import '../widgets/application_history.dart';
import '../widgets/application_status_card.dart';
import '../widgets/help_card.dart';

/// `/application`: where a signed-in applicant lands - status, what to fix,
/// history and help.
class ApplicationStatusPage extends StatelessWidget {
  const ApplicationStatusPage({
    super.key,
    this.repository,
    this.helplineRepository,
    this.justResubmitted = false,
    this.onLogout,
  });

  final ApplicantRepository? repository;
  final HelplineRepository? helplineRepository;

  /// Shows the thank-you notice right after a resubmission.
  final bool justResubmitted;

  /// Test seam; [signOut] by default.
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => ApplicationCubit(repository ?? ApplicantRepository(apiClient: sl<ApiClient>()))..load(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(l10n.applicationStatusKicker),
          actions: [
            IconButton(
              key: const Key('applicantLogout'),
              tooltip: l10n.applicationStatusLogout,
              icon: const Icon(Icons.logout),
              onPressed: onLogout ?? () => signOut(context),
            ),
          ],
        ),
        body: BlocBuilder<ApplicationCubit, ListFormState<ApplicantApplication>>(
          builder: (context, state) {
            final cubit = context.read<ApplicationCubit>();
            final app = state.data;
            if (app == null) {
              return PageBody(maxWidth: Breakpoints.formMaxWidth, children: [
                if (state.loadError != null)
                  InlineError(message: l10n.applicationStatusLoadFailed, onRetry: cubit.load)
                else
                  const SkeletonLoader(lines: 5),
              ]);
            }
            return PageBody(
              maxWidth: Breakpoints.formMaxWidth,
              onRefresh: cubit.load,
              children: [
                _Identity(app: app),
                if (justResubmitted)
                  NoticeBanner(tone: NoticeTone.success, message: l10n.applicationStatusResubmittedNotice),
                ApplicationStatusCard(app: app),
                ApplicationHistory(entries: reviewHistory(app)),
                HelpCard(
                  title: l10n.applicationHelpTitle,
                  body: l10n.applicationHelpBody,
                  repository: helplineRepository,
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: AppButton(
                    label: l10n.applicationStatusChangePassword,
                    icon: Icons.key_outlined,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => context.go(applicantChangePassword),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.app});

  final ApplicantApplication app;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final photo = app.photoPath;
    final submitted = app.submittedAt;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: theme.colorScheme.primaryContainer,
            foregroundImage: photo == null ? null : NetworkImage(AppConfig.fileUrl(photo)),
            onForegroundImageError: photo == null ? null : (_, __) {},
            child: Icon(Icons.person_outline, color: theme.colorScheme.onPrimaryContainer),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(app.fullName, style: theme.textTheme.titleLarge),
                if (submitted != null)
                  Text(
                    l10n.applicationStatusSubmittedOn(bnDate(submitted, locale: l10n.localeName)),
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
