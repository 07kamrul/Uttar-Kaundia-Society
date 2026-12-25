import '../../core/navigation/nav_items.dart';
import '../../l10n/app_localizations.dart';

/// Tile label. The hubs word a few entries more plainly than the old menu.
String hubTileLabel(AppLocalizations loc, NavItem item) => switch (item.route) {
      '/resolution-book' => loc.navMeetingDecisions,
      '/fund-transparency' => loc.navAccounts,
      '/roadmap' => loc.navOurPlan,
      '/complaints' => loc.navComplaintsHelp,
      '/property-requests/new' => loc.navNewPropertyRequest,
      _ => item.labelKey(loc),
    };

/// One-line explanation under a hub tile; null when there is none.
String? hubTileDescription(AppLocalizations loc, String route) => switch (route) {
      '/notices' => loc.hubTileDescNotices,
      '/events' => loc.hubTileDescEvents,
      '/resolution-book' => loc.hubTileDescResolutionBook,
      '/fund-transparency' => loc.hubTileDescAccounts,
      '/roadmap' => loc.hubTileDescRoadmap,
      '/committee-registry' => loc.hubTileDescCommitteeRegistry,
      '/elections' => loc.hubTileDescElections,
      '/welfare-fund' => loc.hubTileDescWelfareFund,
      '/complaints' => loc.hubTileDescComplaints,
      '/complaints/land-protection' => loc.hubTileDescLandProtection,
      '/service-standard' => loc.hubTileDescServiceStandard,
      '/emergency-help' => loc.hubTileDescEmergencyHelp,
      '/petitions' => loc.hubTileDescPetitions,
      '/amendments' => loc.hubTileDescAmendments,
      '/neighbours' => loc.hubTileDescNeighbours,
      '/plot-map' => loc.hubTileDescPlotMap,
      _ => null,
    };
