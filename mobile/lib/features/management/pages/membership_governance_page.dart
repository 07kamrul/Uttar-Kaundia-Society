import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/format/bn_format.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/presentation/list_form_cubit.dart';
import '../../member/presentation/widgets/member_ui.dart' show Gutter;
import '../../registers/pages/register_widgets.dart' show sessionPermissions;
import '../data/membership_governance_repository.dart';
import '../presentation/bloc/membership_governance_cubits.dart';
import 'membership_actions_tab.dart';
import 'membership_appeals_tab.dart';
import 'membership_governance_tabs.dart';

/// The tabs with the permission the backend asks for their list.
enum _Tab {
  waivers('member_waiver.manage'),
  actions('member_suspension.manage'),
  appeals('membership_appeal.manage'),
  corrections('member.manage'),
  arrears('member.view_all');

  const _Tab(this.permission);

  final String permission;
}

/// `/membership-governance` (Angular MembershipGovernanceComponent): waivers,
/// suspension/termination, appeals, data corrections and arrears. A tab
/// without its permission is hidden and its list is never asked for.
class MembershipGovernancePage extends StatefulWidget {
  const MembershipGovernancePage({super.key, this.repository, this.permissions});

  final MembershipGovernanceRepository? repository;

  /// The session's permissions by default.
  final Set<String>? permissions;

  @override
  State<MembershipGovernancePage> createState() => _MembershipGovernancePageState();
}

class _MembershipGovernancePageState extends State<MembershipGovernancePage> {
  late final _repository =
      widget.repository ?? MembershipGovernanceRepository(apiClient: sl<ApiClient>());
  late final _tabs = [
    for (final tab in _Tab.values)
      if ((widget.permissions ?? sessionPermissions()).contains(tab.permission)) tab,
  ];
  late _Tab? _tab = _tabs.firstOrNull;
  final _draft = NoticeDraft();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final header = PageHeader(
      title: l.membershipGovernanceTitle,
      subtitle: l.membershipGovernanceSubtitle,
      icon: Icons.shield_outlined,
    );
    final tab = _tab;
    if (tab == null) return PageBody(children: [header, EmptyState(message: l.membershipGovernanceEmptyArrears)]);
    return MultiBlocProvider(
      providers: [
        for (final t in _tabs) _provider(t),
        if (_tabs.contains(_Tab.actions)) BlocProvider(create: (_) => SuspensionNoticeCubit(_repository)),
      ],
      child: Builder(
        builder: (context) => PageBody(
          onRefresh: _cubit(context, tab).load,
          children: [header, _tabBar(context, tab), _content(context, tab)],
        ),
      ),
    );
  }

  /// All lists are read at the start: the tabs show how much is waiting.
  BlocProvider _provider(_Tab tab) => switch (tab) {
        _Tab.waivers => BlocProvider<WaiverDecisionsCubit>(create: (_) => WaiverDecisionsCubit(_repository)..load()),
        _Tab.actions => BlocProvider<MembershipActionsCubit>(create: (_) => MembershipActionsCubit(_repository)..load()),
        _Tab.appeals => BlocProvider<AppealReviewersCubit>(create: (_) => AppealReviewersCubit(_repository)..load()),
        _Tab.corrections =>
          BlocProvider<CorrectionDecisionsCubit>(create: (_) => CorrectionDecisionsCubit(_repository)..load()),
        _Tab.arrears => BlocProvider<ArrearsCubit>(create: (_) => ArrearsCubit(_repository)..load()),
      };

  GovernanceListCubit<Object> _cubit(BuildContext context, _Tab tab) => switch (tab) {
        _Tab.waivers => context.read<WaiverDecisionsCubit>(),
        _Tab.actions => context.read<MembershipActionsCubit>(),
        _Tab.appeals => context.read<AppealReviewersCubit>(),
        _Tab.corrections => context.read<CorrectionDecisionsCubit>(),
        _Tab.arrears => context.read<ArrearsCubit>(),
      };

  Widget _content(BuildContext context, _Tab tab) => switch (tab) {
        _Tab.waivers => const WaiversTab(),
        _Tab.actions => ActionsTab(draft: _draft, nameOf: (id) => _nameOf(context, id)),
        _Tab.appeals => const AppealsTab(),
        _Tab.corrections => const CorrectionsTab(),
        _Tab.arrears => const ArrearsTab(),
      };

  /// Arrears lists every member; without it an earlier case may know the name.
  String? _nameOf(BuildContext context, int memberId) =>
      (_tabs.contains(_Tab.arrears) ? context.read<ArrearsCubit>().nameOf(memberId) : null) ??
      context.read<MembershipActionsCubit>().nameOf(memberId);

  Widget _tabBar(BuildContext context, _Tab selected) => Gutter(
        vertical: 6,
        child: Wrap(spacing: 8, runSpacing: 4, children: [
          for (final tab in _tabs)
            BlocBuilder<GovernanceListCubit<Object>, ListFormState<List<Object>>>(
              bloc: _cubit(context, tab),
              builder: (context, _) => _chip(context, tab, isSelected: tab == selected),
            ),
        ]),
      );

  Widget _chip(BuildContext context, _Tab tab, {required bool isSelected}) {
    final l = AppLocalizations.of(context);
    final cubit = _cubit(context, tab);
    return ChoiceChip(
      key: Key('governanceTab_${tab.name}'),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      selected: isSelected,
      label: Wrap(spacing: 4, children: [
        Text(switch (tab) {
          _Tab.waivers => l.membershipGovernanceTabsWaivers,
          _Tab.actions => l.membershipGovernanceTabsActions,
          _Tab.appeals => l.membershipGovernanceTabsAppeals,
          _Tab.corrections => l.membershipGovernanceTabsCorrections,
          _Tab.arrears => l.membershipGovernanceTabsArrears,
        }),
        if (cubit.count != null) Text('(${bnNumber(cubit.count!, locale: l.localeName)})'),
      ]),
      onSelected: (_) {
        setState(() => _tab = tab);
        cubit.load();
      },
    );
  }
}
