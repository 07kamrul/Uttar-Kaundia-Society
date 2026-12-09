import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  OnInit,
  computed,
  inject,
  signal,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { TranslatePipe } from '@ngx-translate/core';
import { AuthService } from '../../../../core/services/auth.service';
import { ElectionsService, type Election } from '../../../../core/services/elections.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { BnDatePipe } from '../../../../shared/pipes/bn-pipes';
import { MY_LAND_TILES, ORGANISATION_TILES, isNavItemVisible } from '../../../shell/nav-areas';
import type { NavItem } from '../../../shell/nav-config';
import { tileDescriptionKey } from './hub-tile-descriptions';
import { MyLandPropertiesComponent } from './my-land-properties.component';

type HubKind = 'my-land' | 'organisation';

const ELECTION_ROUTE = '/elections';
const NEW_PROPERTY_ROUTE = '/property-requests/new';
const ACTIVE_ELECTION_STATUSES = ['nominations_open', 'voting'];

export interface ElectionBannerView {
  readonly title: string;
  readonly closesKey: string;
  readonly closesOn: string;
}

/** Banner copy for a running election: which deadline is next depends on the phase. */
export function toElectionBanner(election: Election): ElectionBannerView {
  const isVoting = election.status === 'voting';
  return {
    title: election.title,
    closesKey: isVoting ? 'hub.election.votingClose' : 'hub.election.nominationsClose',
    closesOn: isVoting ? election.votingEnd : election.nominationEnd,
  };
}

/**
 * "আমার জমি" and "সংগঠন" hubs. Tiles follow the same permission rules as the
 * old menu items; nothing here is a new capability. "আমার জমি" also lists the
 * member's own properties (read from the existing profile endpoint).
 */
@Component({
  selector: 'app-hub',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [RouterLink, TranslatePipe, IconComponent, BnDatePipe, MyLandPropertiesComponent],
  templateUrl: './hub.component.html',
  styleUrl: './hub.component.scss',
})
export class HubComponent implements OnInit {
  private readonly auth = inject(AuthService);
  private readonly flags = inject(FeatureFlagService);
  private readonly elections = inject(ElectionsService);
  private readonly destroyRef = inject(DestroyRef);
  readonly kind: HubKind =
    inject(ActivatedRoute).snapshot.data['hub'] === 'my-land' ? 'my-land' : 'organisation';

  readonly titleKey = this.kind === 'my-land' ? 'hub.myLand.title' : 'hub.organisation.title';
  private readonly activeElection = signal<Election | null>(null);
  readonly electionActive = computed(() => this.activeElection() !== null);
  readonly electionBanner = computed(() => {
    const election = this.activeElection();
    return election ? toElectionBanner(election) : null;
  });

  private readonly visible = computed(() => {
    const source = this.kind === 'my-land' ? MY_LAND_TILES : ORGANISATION_TILES;
    return source.filter((t) =>
      isNavItemVisible(t, this.auth.role, (keys) => this.auth.hasAnyPermission(keys)),
    );
  });

  /** "আমার জমি": the new-property request is a button, and gates the property list. */
  readonly newPropertyTile = computed(
    () => this.visible().find((t) => t.route === NEW_PROPERTY_ROUTE) ?? null,
  );

  /** Tiles without a heading; elections first while an election is running. */
  readonly mainTiles = computed<NavItem[]>(() => {
    const mergedEntries = this.flags.isEnabled('nav_merged_entries');
    const plain = this.visible().filter(
      (t) => t.route !== NEW_PROPERTY_ROUTE && (!t.group || (t.group === 'help' && !mergedEntries)),
    );
    if (!this.electionActive()) return plain;
    return [
      ...plain.filter((t) => t.route === ELECTION_ROUTE),
      ...plain.filter((t) => t.route !== ELECTION_ROUTE),
    ];
  });
  readonly helpTiles = computed(() =>
    this.flags.isEnabled('nav_merged_entries')
      ? this.visible().filter((t) => t.group === 'help')
      : [],
  );
  readonly moreTiles = computed(() => this.visible().filter((t) => t.group === 'more'));

  ngOnInit(): void {
    if (this.kind !== 'organisation' || !this.visible().some((t) => t.route === ELECTION_ROUTE))
      return;
    this.elections
      .listElections()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (page) =>
          this.activeElection.set(
            page.items.find((e) => ACTIVE_ELECTION_STATUSES.includes(e.status)) ?? null,
          ),
        // The banner is a nice-to-have: without it the elections tile still works.
        error: () => this.activeElection.set(null),
      });
  }

  descriptionKey(tile: NavItem): string | null {
    return tileDescriptionKey(tile.route);
  }
}
