import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  computed,
  inject,
  signal,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { RouterLink } from '@angular/router';
import { TranslatePipe, TranslateService } from '@ngx-translate/core';
import { catchError, forkJoin, of } from 'rxjs';
import { PROPERTY_TYPE_LABEL_KEYS } from '../../../../core/models/registration.model';
import {
  MemberService,
  type MemberProperty,
  type MemberPropertyRequest,
} from '../../../../core/services/member.service';
import { EmptyStateComponent } from '../../../../shared/empty-state/empty-state.component';
import { IconComponent, type IconName } from '../../../../shared/icon/icon.component';
import { LoadErrorComponent } from '../../../../shared/load-error/load-error.component';
import { BnNumberPipe } from '../../../../shared/pipes/bn-pipes';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';

type PropertyStatus = 'approved' | 'pending' | 'needsDag';

interface StatusView {
  readonly kind: PropertyStatus;
  readonly labelKey: string;
  readonly icon: IconName;
}

export interface PropertyCardView {
  readonly property: MemberProperty;
  readonly index: number;
  readonly typeLabel: string;
  readonly coOwnerCount: number;
  readonly status: StatusView;
}

export interface DocRowView {
  readonly key: string;
  readonly docType: string;
  readonly propertyId: number;
  readonly propertyIndex: number;
  readonly isUploaded: boolean;
}

const STATUS_VIEWS: Readonly<Record<PropertyStatus, StatusView>> = {
  approved: { kind: 'approved', labelKey: 'member.profile.statusApproved', icon: 'check-circle' },
  pending: { kind: 'pending', labelKey: 'hub.myLand.statusPending', icon: 'search' },
  needsDag: { kind: 'needsDag', labelKey: 'hub.myLand.statusNeedsDag', icon: 'alert' },
};

/** Status shown on a property card, derived only from data the API already returns. */
export function propertyStatus(
  property: MemberProperty,
  requests: readonly MemberPropertyRequest[],
): PropertyStatus {
  if (requests.some((r) => r.status === 'pending' && r.propertyId === property.id))
    return 'pending';
  if (!property.dagNoCs && !property.dagNoRs) return 'needsDag';
  return 'approved';
}

/**
 * "আমার জমি" property cards and the "কাগজপত্র" checklist. Reads the member's
 * own profile; pending property requests only refine the status chip, so a
 * failed request lookup never hides the cards.
 */
@Component({
  selector: 'app-my-land-properties',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    RouterLink,
    TranslatePipe,
    IconComponent,
    BnNumberPipe,
    EmptyStateComponent,
    LoadErrorComponent,
    SectionLoaderComponent,
  ],
  templateUrl: './my-land-properties.component.html',
  styleUrl: './my-land-properties.component.scss',
})
export class MyLandPropertiesComponent {
  private readonly member = inject(MemberService);
  private readonly translate = inject(TranslateService);
  private readonly destroyRef = inject(DestroyRef);

  readonly loading = signal(true);
  readonly error = signal<unknown>(null);
  private readonly properties = signal<MemberProperty[]>([]);
  private readonly requests = signal<MemberPropertyRequest[]>([]);

  readonly cards = computed<PropertyCardView[]>(() =>
    this.properties().map((property, i) => ({
      property,
      index: i + 1,
      typeLabel: this.typeLabel(property),
      coOwnerCount: property.jointOwnerCount ?? property.coOwners.length,
      status: STATUS_VIEWS[propertyStatus(property, this.requests())],
    })),
  );

  readonly docRows = computed<DocRowView[]>(() =>
    this.properties().flatMap((property, i) =>
      property.applicableDocs.map((doc) => ({
        key: `${property.id}-${doc.id}`,
        docType: doc.docType,
        propertyId: property.id,
        propertyIndex: i + 1,
        isUploaded: !!doc.filePath,
      })),
    ),
  );

  readonly hasManyProperties = computed(() => this.properties().length > 1);

  constructor() {
    this.load();
  }

  load(): void {
    this.loading.set(true);
    this.error.set(null);
    forkJoin({
      profile: this.member.getProfile(),
      requests: this.member
        .getPropertyRequests()
        .pipe(catchError(() => of([] as MemberPropertyRequest[]))),
    })
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: ({ profile, requests }) => {
          this.properties.set(profile.properties ?? []);
          this.requests.set(requests);
          this.loading.set(false);
        },
        error: (err: unknown) => {
          this.error.set(err);
          this.loading.set(false);
        },
      });
  }

  private typeLabel(property: MemberProperty): string {
    const labels = property.propertyType.map((t) => {
      const key = PROPERTY_TYPE_LABEL_KEYS[t];
      return key ? this.translate.instant(`registration.property.typeOptions.${key}`) : t;
    });
    return [...labels, property.propertyTypeOther ?? ''].filter(Boolean).join(' / ');
  }
}
