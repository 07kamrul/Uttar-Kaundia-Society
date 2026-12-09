/**
 * One-line descriptions for hub tiles, keyed by route. Kept here (not in the
 * shared nav config) because only the hub pages show them.
 */
const HUB_TILE_DESCRIPTIONS: Readonly<Record<string, string>> = {
  '/notices': 'hub.tileDesc.notices',
  '/events': 'hub.tileDesc.events',
  '/resolution-book': 'hub.tileDesc.resolutionBook',
  '/fund-transparency': 'hub.tileDesc.accounts',
  '/roadmap': 'hub.tileDesc.roadmap',
  '/committee-registry': 'hub.tileDesc.committeeRegistry',
  '/elections': 'hub.tileDesc.elections',
  '/welfare-fund': 'hub.tileDesc.welfareFund',
  '/complaints': 'hub.tileDesc.complaints',
  '/complaints/land-protection': 'hub.tileDesc.landProtection',
  '/service-standard': 'hub.tileDesc.serviceStandard',
  '/emergency-help': 'hub.tileDesc.emergencyHelp',
  '/petitions': 'hub.tileDesc.petitions',
  '/amendments': 'hub.tileDesc.amendments',
  '/neighbours': 'hub.tileDesc.neighbours',
  '/plot-map': 'hub.tileDesc.plotMap',
};

export function tileDescriptionKey(route: string): string | null {
  return HUB_TILE_DESCRIPTIONS[route] ?? null;
}
