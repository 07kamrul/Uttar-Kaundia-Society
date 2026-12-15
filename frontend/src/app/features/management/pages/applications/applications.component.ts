import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  computed,
  inject,
  signal,
} from '@angular/core';
import { takeUntilDestroyed, toSignal } from '@angular/core/rxjs-interop';
import { ActivatedRoute, Router } from '@angular/router';
import { TranslatePipe } from '@ngx-translate/core';
import { AdminTodayService } from '../../../../core/services/admin-today.service';
import { AuthService } from '../../../../core/services/auth.service';
import { BnNumberPipe } from '../../../../shared/pipes/bn-pipes';
import { MembershipReviewComponent } from '../membership-review/membership-review.component';
import { SubmissionsListComponent } from '../submissions-list/submissions-list.component';

type ApplicationsTab = 'registrations' | 'membership';

const TAB_PERMISSION: Record<ApplicationsTab, string> = {
  registrations: 'membership.review',
  membership: 'membership_application.manage',
};

/** "আবেদন": the two intake queues in one place (admin_console). The old routes stay. */
import { PageHeaderComponent } from '../../../../shared/page-header/page-header.component';
@Component({
  selector: 'app-applications',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    PageHeaderComponent,
    TranslatePipe,
    BnNumberPipe,
    SubmissionsListComponent,
    MembershipReviewComponent,
  ],
  templateUrl: './applications.component.html',
  styleUrl: './applications.component.scss',
})
export class ApplicationsComponent {
  private readonly auth = inject(AuthService);
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);
  private readonly todayService = inject(AdminTodayService);
  private readonly query = toSignal(this.route.queryParamMap, {
    initialValue: this.route.snapshot.queryParamMap,
  });

  /** Waiting counts per tab from GET /admin/today; null until loaded or when unavailable. */
  private readonly counts = signal<Record<ApplicationsTab, number | null> | null>(null);

  /** A tab is hidden without its permission. */
  readonly tabs = computed(() =>
    (Object.keys(TAB_PERMISSION) as ApplicationsTab[]).filter((t) =>
      this.auth.hasPermission(TAB_PERMISSION[t]),
    ),
  );

  readonly active = computed<ApplicationsTab | null>(() => {
    const wanted = this.query().get('tab');
    const tabs = this.tabs();
    return tabs.find((t) => t === wanted) ?? tabs[0] ?? null;
  });

  constructor() {
    // The counts are a convenience: if they fail the tabs still work without them.
    this.todayService
      .today()
      .pipe(takeUntilDestroyed(inject(DestroyRef)))
      .subscribe({
        next: (today) => {
          const a = today.applications;
          this.counts.set({
            registrations: a?.registrationsPending ?? null,
            membership: a?.membershipApplicationsOpen ?? null,
          });
        },
        error: () => this.counts.set(null),
      });
  }

  countFor(tab: ApplicationsTab): number | null {
    return this.counts()?.[tab] ?? null;
  }

  select(tab: ApplicationsTab): void {
    void this.router.navigate([], {
      relativeTo: this.route,
      queryParams: { tab },
      queryParamsHandling: 'merge',
    });
  }
}
