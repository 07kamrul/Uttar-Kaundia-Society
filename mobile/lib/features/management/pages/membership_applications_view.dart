import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/feature_flags/feature_flag.dart';
import '../../../core/feature_flags/feature_flag_builder.dart' show flagEnabled;
import '../../../core/format/bn_format.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_error_messages.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/download_utils.dart';
import '../../../shared/widgets/widgets.dart';
import '../../member/presentation/widgets/member_ui.dart' show Gutter;
import '../../registration/data/config_list_repository.dart';
import '../data/console_repository.dart';
import '../domain/console_entities.dart';
import '../presentation/bloc/console_cubits.dart';
import '../presentation/widgets/management_page_kit.dart';
import '../presentation/widgets/management_widgets.dart';
import '../presentation/widgets/membership_application_card.dart';
import '../presentation/widgets/queue_search_field.dart';

/// Config-list category with the admin-editable application reject reasons.
const kApplicationRejectReasonCategory = 'reject_reason_application';

/// Used when the config list is empty or cannot be loaded.
const kApplicationRejectReasonFallback = [
  'কাগজপত্র অস্পষ্ট',
  'খতিয়ান/দাগ মিলছে না',
  'ছবি স্পষ্ট নয়',
  'ডুপ্লিকেট আবেদন',
];

/// Membership application review (Angular membership-review): the page behind
/// /membership-review and the second tab of /applications. The search box and
/// the ready-made reject reasons belong to admin_console.
class MembershipApplicationsView extends StatelessWidget {
  const MembershipApplicationsView({
    super.key,
    this.repository,
    this.searchEnabled,
    this.reasonSuggestions,
    this.openFile = saveAndOpenFile,
  });

  final MembershipApplicationRepository? repository;

  /// Search box and ready-made reasons (admin_console); the flag when null.
  final bool? searchEnabled;
  final Future<List<String>> Function()? reasonSuggestions;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final console = searchEnabled ?? flagEnabled(FeatureFlag.adminConsole);
    return BlocProvider(
      create: (_) => MembershipApplicationsCubit(
          repository: repository ?? MembershipApplicationRepository(apiClient: sl<ApiClient>()))
        ..load(),
      child: _ReviewBody(
        searchEnabled: console,
        reasonSuggestions: console ? reasonSuggestions ?? _configuredReasons : () async => const [],
        openFile: openFile,
      ),
    );
  }

  static Future<List<String>> _configuredReasons() => ConfigListRepository(apiClient: sl<ApiClient>())
      .getValues(kApplicationRejectReasonCategory, kApplicationRejectReasonFallback);
}

class _ReviewBody extends StatelessWidget {
  const _ReviewBody({required this.searchEnabled, required this.reasonSuggestions, required this.openFile});

  final bool searchEnabled;
  final Future<List<String>> Function() reasonSuggestions;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<MembershipApplicationsCubit, LoadState<MembershipApplication>>(
      listenWhen: (a, b) => a.actionError != b.actionError && b.actionError != null,
      listener: (context, state) {
        // An open reject dialog shows its own error next to the typed reason.
        if (ModalRoute.of(context)?.isCurrent ?? true) {
          showAppToast(context, apiErrorMessage(l, state.actionError!), error: true);
        }
      },
      builder: (context, state) {
        final cubit = context.read<MembershipApplicationsCubit>();
        return PageBody(
          onRefresh: cubit.load,
          children: [
            PageHeader(icon: Icons.badge_outlined, title: l.membershipReviewTitle),
            if (searchEnabled) QueueSearchField(onChanged: cubit.setSearch),
            _StatusFilters(selected: cubit.status, onSelected: cubit.setStatus),
            const SizedBox(height: 8),
            ReloadingBar(visible: state.loading && state.items.isNotEmpty),
            ..._list(context, cubit, state),
          ],
        );
      },
    );
  }

  List<Widget> _list(
      BuildContext context, MembershipApplicationsCubit cubit, LoadState<MembershipApplication> state) {
    final l = AppLocalizations.of(context);
    if (state.loading && state.items.isEmpty) return const [SkeletonLoader(lines: 3, height: 110)];
    if (state.loadFailed) return [InlineError(message: l.maLoadError, onRetry: cubit.load)];
    if (state.items.isEmpty) return [EmptyState(message: l.membershipReviewEmpty)];
    return [
      for (final app in state.items)
        MembershipApplicationCard(
          key: Key('maCard_${app.id}'),
          app: app,
          isBusy: state.busyId == app.id,
          isLocked: state.loading || state.busyId != null,
          onStart: () => cubit.startReview(app),
          onApprove: () => _approve(context, app),
          onReject: () => _reject(context, app),
          onLetter: () => _openLetter(context, app),
        ),
    ];
  }

  Future<void> _approve(BuildContext context, MembershipApplication app) async {
    final l = AppLocalizations.of(context);
    final cubit = context.read<MembershipApplicationsCubit>();
    final yes = await confirmDialog(
      context,
      title: l.membershipReviewApproveConfirmTitle,
      message: l.membershipReviewApproveConfirmMessage(
          app.fullName, bnNumber(app.applicationNo, locale: l.localeName)),
      confirmLabel: l.membershipReviewApprove,
    );
    if (yes) await cubit.approve(app);
  }

  Future<void> _reject(BuildContext context, MembershipApplication app) async {
    final l = AppLocalizations.of(context);
    final cubit = context.read<MembershipApplicationsCubit>();
    await showReasonDialog(
      context,
      title: l.maRejectTitle,
      summary: '${bnNumber(app.applicationNo, locale: l.localeName)} · ${app.fullName}',
      suggestions: reasonSuggestions(),
      label: l.membershipReviewRejectReason,
      confirmLabel: l.membershipReviewConfirmReject,
      validator: (text) => text.isEmpty ? l.govFieldRequired : null,
      onSubmit: (reason) async =>
          await cubit.reject(app, reason) ? null : apiErrorMessage(l, cubit.state.actionError ?? Object()),
    );
  }

  Future<void> _openLetter(BuildContext context, MembershipApplication app) async {
    final l = AppLocalizations.of(context);
    final bytes = await context.read<MembershipApplicationsCubit>().letter(app);
    if (bytes == null) return;
    try {
      await openFile(bytes, '${app.applicationNo}.pdf');
    } catch (_) {
      if (context.mounted) showAppToast(context, l.adminSubmissionDetailErrorsDownloadFailed, error: true);
    }
  }
}

class _StatusFilters extends StatelessWidget {
  const _StatusFilters({required this.selected, required this.onSelected});

  /// null = all.
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Gutter(
      child: Wrap(
        spacing: 8,
        children: [
          for (final (value, label) in [
            ('received', l.membershipReviewFiltersReceived),
            ('under_review', l.membershipReviewFiltersUnderReview),
            ('approved', l.membershipReviewFiltersApproved),
            ('rejected', l.membershipReviewFiltersRejected),
            (null, l.membershipReviewFiltersAll),
          ])
            ChoiceChip(
              key: Key('maFilter_${value ?? 'all'}'),
              label: Text(label),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              selected: selected == value,
              onSelected: (_) => onSelected(value),
            ),
        ],
      ),
    );
  }
}
