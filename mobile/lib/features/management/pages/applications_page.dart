import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/format/bn_format.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../member/presentation/widgets/member_ui.dart' show Gutter;
import '../data/admin_repository.dart';
import '../domain/today_entities.dart';
import '../presentation/bloc/today_cubit.dart';
import 'membership_applications_view.dart';
import 'submissions_list_page.dart';

export 'membership_applications_view.dart';

const _registrationsPermission = 'membership.review';
const _membershipPermission = 'membership_application.manage';

/// "আবেদন": the two intake queues in one place (admin_console). A tab is
/// hidden without its permission; the old routes stay.
class ApplicationsPage extends StatefulWidget {
  const ApplicationsPage({
    super.key,
    this.initialTab,
    this.can,
    this.registrationsBuilder,
    this.membershipBuilder,
    this.onTabChanged,
    this.todayRepository,
  });

  /// `registrations` or `membership` (the `?tab=` value).
  final String? initialTab;

  /// Permission check; the session's by default.
  final bool Function(String)? can;
  final WidgetBuilder? registrationsBuilder;
  final WidgetBuilder? membershipBuilder;

  /// Lets the router keep the tab in the URL.
  final ValueChanged<String>? onTabChanged;

  /// Source of the waiting counts on the tabs.
  final AdminRepository? todayRepository;

  @override
  State<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends State<ApplicationsPage> {
  String? _tab;

  @override
  void didUpdateWidget(ApplicationsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The address changed (back button, a link): it decides the tab again.
    if (oldWidget.initialTab != widget.initialTab) _tab = null;
  }

  bool _can(String p) => (widget.can ?? sl<SessionManager>().session?.can ?? (_) => false)(p);

  List<String> get _tabs => [
        if (_can(_registrationsPermission)) 'registrations',
        if (_can(_membershipPermission)) 'membership',
      ];

  String? get _active {
    final tabs = _tabs;
    final wanted = _tab ?? widget.initialTab;
    return tabs.contains(wanted) ? wanted : (tabs.isEmpty ? null : tabs.first);
  }

  void _select(String tab) {
    setState(() => _tab = tab);
    widget.onTabChanged?.call(tab);
  }

  /// The counts are a convenience: without them the tabs still work.
  AdminRepository? get _countSource =>
      widget.todayRepository ??
      (sl.isRegistered<ApiClient>() ? AdminRepository(apiClient: sl<ApiClient>()) : null);

  @override
  Widget build(BuildContext context) {
    final active = _active;
    return Column(
      children: [
        Gutter(vertical: 8, child: _tabBar(active)),
        Expanded(
          child: switch (active) {
            'registrations' => (widget.registrationsBuilder ?? (_) => const SubmissionsListPage())(context),
            'membership' => (widget.membershipBuilder ?? (_) => const MembershipApplicationsView())(context),
            _ => EmptyState(message: AppLocalizations.of(context).maEmpty),
          },
        ),
      ],
    );
  }

  Widget _tabBar(String? active) {
    final source = _countSource;
    if (source == null) return _chips(active, null);
    return BlocProvider(
      create: (_) => TodayCubit(repository: source)..load(),
      child: BlocBuilder<TodayCubit, TodayState>(
        builder: (context, state) => _chips(active, state.summary?.applications),
      ),
    );
  }

  Widget _chips(String? active, TodayApplications? counts) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      children: [
        for (final (tab, label, count) in [
          ('registrations', l.adminApplicationsTabRegistrations, counts?.registrationsPending),
          ('membership', l.adminApplicationsTabMembership, counts?.membershipApplicationsOpen),
        ])
          if (_tabs.contains(tab))
            ChoiceChip(
              key: Key('applicationsTab_$tab'),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              label: Wrap(spacing: 4, children: [
                Text(label),
                if (count != null) Text('(${bnNumber(count, locale: l.localeName)})'),
              ]),
              selected: active == tab,
              onSelected: (_) => _select(tab),
            ),
      ],
    );
  }
}
