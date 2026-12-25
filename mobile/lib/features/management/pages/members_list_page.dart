import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injector.dart';
import '../../../core/feature_flags/feature_flag.dart';
import '../../../core/feature_flags/feature_flag_builder.dart' show flagEnabled;
import '../../../core/network/api_client.dart';
import '../../../core/enums/enums.dart';
import '../../../core/format/bn_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../member/presentation/widgets/member_ui.dart' show Gutter, PagerBar;
import '../data/admin_repository.dart';
import '../domain/admin_entities.dart';
import '../domain/member_list_view.dart';
import '../presentation/bloc/bloc_actions.dart';
import '../presentation/bloc/members_bloc.dart';
import '../presentation/widgets/management_widgets.dart';
import '../presentation/widgets/queue_search_field.dart';
import 'submissions_list_page.dart';

/// All members (Angular members-list): list-cards with ID / name / mobile /
/// status / চাঁদার অবস্থা, eye -> read-only detail, delete with confirm.
class MembersListPage extends StatelessWidget {
  final String? id;
  final String? propertyId;
  final String? returnUrl;

  const MembersListPage(
      {super.key,
      this.id,
      this.propertyId,
      this.returnUrl,
      this.repository,
      this.searchEnabled});

  /// Test seam; the live repository by default.
  final AdminRepository? repository;

  /// Search box (admin_console); read from the feature flag when null.
  final bool? searchEnabled;

  @override
  Widget build(BuildContext context) {
    final canManage =
        sl<SessionManager>().session?.can('member.manage') ?? false;
    return BlocProvider(
      create: (_) => MembersBloc(
          repository: repository ?? AdminRepository(apiClient: sl<ApiClient>()))
        ..add(const MembersLoadRequested()),
      child: _MembersView(
        canManage: canManage,
        searchEnabled: searchEnabled ?? flagEnabled(FeatureFlag.adminConsole),
      ),
    );
  }
}

class _MembersView extends StatefulWidget {
  const _MembersView({required this.canManage, this.searchEnabled = false});

  final bool canManage;
  final bool searchEnabled;

  @override
  State<_MembersView> createState() => _MembersViewState();
}

class _MembersViewState extends State<_MembersView> {
  SubmissionStatus? _status;
  bool _dueOnly = false;
  int _page = 1;

  /// Every new filter or search starts at the first page.
  void _filter(VoidCallback change) => setState(() {
        change();
        _page = 1;
      });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocConsumer<MembersBloc, MembersState>(
      listener: (context, state) {
        // Load failures render inline; toast action failures on a loaded list.
        if (state.error != null && state.items.isNotEmpty) {
          showAppToast(context, describeApiError(context, state.error),
              error: true);
        }
      },
      builder: (context, state) {
        final bloc = context.read<MembersBloc>();
        final isLoaded = !state.loading && (state.error == null || state.items.isNotEmpty);
        return PageBody(
          onRefresh: () => reloadAndWait(
              bloc, const MembersLoadRequested(), whileLoading: (s) => s.loading),
          children: [
            PageHeader(
              icon: Icons.groups_outlined,
              title: loc.adminMembersListTitle,
              subtitle: loc.adminMembersListSubtitle,
            ),
            if (isLoaded)
              Gutter(
                child: Text(
                  loc.adminMembersListTotal(bnNumber(state.items.length, locale: loc.localeName)),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            if (widget.searchEnabled)
              QueueSearchField(
                  // The total above comes and goes; the key keeps what was typed.
                  key: const ValueKey('memberSearch'),
                  onChanged: (q) => _filter(() => bloc.add(MembersSearchChanged(q)))),
            _filters(loc),
            ..._content(loc, bloc, state),
          ],
        );
      },
    );
  }

  Widget _filters(AppLocalizations loc) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ManagementFilterChips<SubmissionStatus?>(
            label: loc.adminMembersListFiltersLabel,
            selected: _status,
            options: [
              (null, loc.adminMembersListFiltersAll),
              for (final s in const [
                SubmissionStatus.approved,
                SubmissionStatus.pending,
                SubmissionStatus.rejected,
              ])
                (s, statusLabel(loc, s)),
            ],
            onSelected: (status) => _filter(() => _status = status),
          ),
          Gutter(
            child: FilterChip(
              key: const Key('membersDueOnly'),
              label: Text(loc.adminMembersListFiltersHasDues),
              selected: _dueOnly,
              onSelected: (on) => _filter(() => _dueOnly = on),
            ),
          ),
          const SizedBox(height: 8),
        ],
      );

  List<Widget> _content(
      AppLocalizations loc, MembersBloc bloc, MembersState state) {
    if (state.loading) return const [SkeletonLoader(lines: 6, height: 96)];
    if (state.items.isEmpty && state.error != null) {
      return [
        InlineError(
          message: loc.adminMembersListErrorsLoadFailed,
          onRetry: () => bloc.add(const MembersLoadRequested()),
        ),
      ];
    }
    final view = MemberListView(members: state.items, status: _status, dueOnly: _dueOnly, page: _page);
    final rows = view.rows;
    if (rows.isEmpty) {
      return [
        EmptyState(
            message: loc.adminMembersListNoMembers,
            icon: Icons.group_off_outlined),
      ];
    }
    return [
      ManagementRecordGrid(
        children: [
          for (final m in rows)
            _MemberCard(
              member: m,
              canManage: widget.canManage,
              busy: state.busyId == m.id,
            ),
        ],
      ),
      _pager(loc, view),
    ];
  }

  Widget _pager(AppLocalizations loc, MemberListView view) {
    String digits(int n) => bnNumber(n, locale: loc.localeName);
    return PagerBar(
      label: loc.adminMembersListPaginationRange(
          digits(view.rangeStart), digits(view.rangeEnd), digits(view.filtered.length)),
      previousTooltip: loc.commonPreviousPage,
      nextTooltip: loc.commonNextPage,
      onPrevious: view.hasPrevious ? () => setState(() => _page = view.page - 1) : null,
      onNext: view.hasNext ? () => setState(() => _page = view.page + 1) : null,
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.canManage,
    required this.busy,
  });

  final Member member;
  final bool canManage;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final m = member;
    final approved = m.status == SubmissionStatus.approved;
    final overdue = approved && m.dueInstallments > 0;
    void open() => context.go('/members/${m.id}');
    return ManagementRecordCard(
      leading: ManagementAvatar(name: m.fullName),
      title: m.fullName,
      subtitle: m.memberId ?? '—',
      badge: StatusBadge(
        kind: submissionStatusKind(m.status),
        label: statusLabel(loc, m.status),
      ),
      onTap: open,
      actions: [
        if (busy)
          const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2)),
          ),
        IconButton(
          tooltip: loc.adminMembersListViewDetailsTitle,
          icon: const Icon(Icons.visibility_outlined),
          onPressed: open,
        ),
        if (canManage && approved) ...[
          IconButton(
            tooltip: loc.adminMembersListResetPasswordTitle,
            icon: const Icon(Icons.key_outlined),
            onPressed: busy ? null : () => _resetPassword(context, loc),
          ),
          IconButton(
            tooltip: loc.adminMembersListDeleteMemberTitle,
            icon: Icon(Icons.delete_outline,
                color: busy ? null : Theme.of(context).colorScheme.error),
            onPressed: busy ? null : () => _delete(context, loc),
          ),
        ],
      ],
      children: [
        InfoRow.phone(
            label: loc.adminMembersListTableHeadersMobile,
            phone: m.mobile,
            compact: true),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(loc.adminMembersListTableHeadersContributionStatus,
                  style: Theme.of(context).textTheme.bodySmall),
              if (!approved)
                const Text('—')
              else
                StatusBadge(
                  kind: overdue ? StatusKind.pending : StatusKind.approved,
                  label: overdue
                      ? loc.adminMembersListDueMonths(bnNumber(m.dueInstallments, locale: loc.localeName))
                      : loc.adminMembersListFullyPaid,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _resetPassword(BuildContext context, AppLocalizations loc) async {
    final bloc = context.read<MembersBloc>();
    final m = member;
    final confirmed = await confirmDialog(
      context,
      title: loc.adminMembersListResetModalTitle,
      message: '${m.fullName} ${loc.adminMembersListResetModalMessageSuffix}',
      confirmLabel: loc.adminMembersListResetModalConfirmLabel,
    );
    if (!confirmed || !context.mounted) return;
    final completer = Completer<String?>();
    bloc.add(MemberPasswordResetRequested(m.id, completer: completer));
    final String? tempPassword;
    try {
      tempPassword = await completer.future;
    } catch (_) {
      return; // MembersState.error already surfaces the failure.
    }
    if (!context.mounted) return;
    if (tempPassword == null) {
      showAppToast(context, loc.adminMembersListResetModalSuccessMessage(m.fullName));
      return;
    }
    // Email failed: the admin must pass the random temporary password on, so
    // keep it on screen (and selectable) until dismissed.
    final String shownPassword = tempPassword;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(loc.adminMembersListResetModalSuccessNoEmail),
            const SizedBox(height: 12),
            SelectableText(
              shownPassword,
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, AppLocalizations loc) async {
    final bloc = context.read<MembersBloc>();
    final m = member;
    final confirmed = await confirmDialog(
      context,
      title: loc.adminMembersListDeleteModalTitle,
      message: '${m.fullName} ${loc.adminMembersListDeleteModalMessageSuffix}',
      confirmLabel: loc.adminMembersListDeleteModalConfirmLabel,
      destructive: true,
    );
    if (confirmed && context.mounted) {
      await dispatchForBool(bloc, (c) => MemberDeleted(m.id, completer: c));
    }
  }
}
