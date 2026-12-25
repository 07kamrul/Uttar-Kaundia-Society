import 'package:flutter/material.dart';

import '../../core/di/injector.dart';
import '../../core/feature_flags/feature_flag.dart';
import '../../core/feature_flags/feature_flag_builder.dart' show flagEnabled;
import '../../core/navigation/nav_items.dart';
import '../../core/network/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/widgets.dart';
import '../governance/data/governance_repository.dart';
import '../governance/domain/governance_entities.dart';
import 'hub_page.dart';
import 'widgets/election_banner.dart';

const _electionsRoute = '/elections';

/// Complaint-related tiles; one "অভিযোগ / সাহায্য" heading with nav_merged_entries.
const _helpRoutes = {'/complaints', '/complaints/land-protection', '/service-standard', '/emergency-help'};
const _moreRoutes = {'/petitions', '/amendments'};

/// "সংগঠন": notices, meetings, accounts and the governance pages.
class OrganisationHubPage extends StatefulWidget {
  const OrganisationHubPage({super.key, this.can, this.loadElections});

  /// Defaults to the signed-in session; overridable for tests.
  final bool Function(String)? can;

  /// Injected in tests; defaults to the live elections list.
  final Future<List<Election>> Function()? loadElections;

  @override
  State<OrganisationHubPage> createState() => _OrganisationHubPageState();
}

class _OrganisationHubPageState extends State<OrganisationHubPage> {
  late final bool Function(String) _can = widget.can ?? sl<SessionManager>().session?.can ?? (_) => false;
  late final List<NavItem> _items = AppNav.hubItems(NavArea.organisation, can: _can);
  Election? _election;

  @override
  void initState() {
    super.initState();
    if (_items.any((i) => i.route == _electionsRoute)) _loadElection();
  }

  Future<void> _loadElection() async {
    final load = widget.loadElections ?? GovernanceRepository(apiClient: sl<ApiClient>()).listElections;
    Election? election;
    try {
      election = activeElection(await load());
    } catch (_) {
      // The banner is a nice-to-have: without it the elections tile still works.
    }
    if (mounted) setState(() => _election = election);
  }

  List<NavItem> _main({required bool isMerged}) {
    final plain = [
      for (final i in _items)
        if (!_moreRoutes.contains(i.route) && (!isMerged || !_helpRoutes.contains(i.route))) i,
    ];
    if (_election == null) return plain;
    return [
      ...plain.where((i) => i.route == _electionsRoute),
      ...plain.where((i) => i.route != _electionsRoute),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isMerged = flagEnabled(FeatureFlag.navMergedEntries);
    final help = isMerged ? _items.where((i) => _helpRoutes.contains(i.route)).toList() : const <NavItem>[];
    final more = _items.where((i) => _moreRoutes.contains(i.route)).toList();
    final election = _election;
    return PageBody(
      children: [
        PageHeader(title: loc.navAreaOrganisation, icon: Icons.account_balance_outlined),
        if (election != null) ElectionBanner(election: election),
        HubTileGrid(items: _main(isMerged: isMerged)),
        if (help.isNotEmpty) ...[
          SectionTitle(loc.hubComplaintsHelp, key: const Key('hubHelpHeading')),
          HubTileGrid(items: help),
        ],
        if (more.isNotEmpty) ...[
          SectionTitle(loc.hubMore),
          HubRowList(items: more),
        ],
      ],
    );
  }
}
