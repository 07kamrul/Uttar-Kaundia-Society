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
import { TranslatePipe } from '@ngx-translate/core';
import { IconComponent, type IconName } from '../../shared/icon/icon.component';
import { PublicStatsService, type PublicStats } from '../../core/services/public-stats.service';
import { ContentService } from '../../core/services/content.service';
import { HelplineService } from '../../core/services/helpline.service';
import type { EventItem, Notice } from '../../core/models/content.model';
import { SectionLoaderComponent } from '../../shared/section-loader/section-loader.component';
import { LoadErrorComponent } from '../../shared/load-error/load-error.component';
import { EmptyStateComponent } from '../../shared/empty-state/empty-state.component';
import { DateBlockComponent } from '../../shared/date-block/date-block.component';
import { BnTimePipe } from '../../shared/date-block/bn-time.pipe';
import { BnDatePipe, BnNumberPipe, TakaPipe } from '../../shared/pipes/bn-pipes';
import { describePhone } from '../../shared/phone/phone-format';

const LATEST_NOTICES = 3;
const UPCOMING_EVENTS = 2;

const ZERO_STATS: PublicStats = { pendingCount: 0, approvedCount: 0, monthlySubscriptionTotal: 0 };

interface HowStep {
  readonly number: number;
  readonly icon: IconName;
  readonly titleKey: string;
  readonly descKey: string;
}

/** "কীভাবে কাজ করে": apply -> committee review -> member ID & login. */
const HOW_STEPS: readonly HowStep[] = [
  { number: 1, icon: 'doc', titleKey: 'home.steps.applyTitle', descKey: 'home.steps.applyDesc' },
  {
    number: 2,
    icon: 'users',
    titleKey: 'home.steps.reviewTitle',
    descKey: 'home.steps.reviewDesc',
  },
  {
    number: 3,
    icon: 'id-card',
    titleKey: 'home.steps.memberIdTitle',
    descKey: 'home.steps.memberIdDesc',
  },
];

@Component({
  selector: 'app-home',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    RouterLink,
    IconComponent,
    TranslatePipe,
    SectionLoaderComponent,
    LoadErrorComponent,
    EmptyStateComponent,
    DateBlockComponent,
    BnTimePipe,
    BnDatePipe,
    BnNumberPipe,
    TakaPipe,
  ],
  templateUrl: './home.component.html',
  styleUrl: './home.component.scss',
})
export class HomeComponent {
  private readonly publicStats = inject(PublicStatsService);
  private readonly content = inject(ContentService);
  private readonly helplineService = inject(HelplineService);
  private readonly destroyRef = inject(DestroyRef);

  protected readonly steps = HOW_STEPS;

  readonly stats = signal<PublicStats>(ZERO_STATS);

  readonly notices = signal<Notice[]>([]);
  readonly noticesLoading = signal(true);
  readonly noticesError = signal<unknown>(null);
  readonly latestNotices = computed(() => this.notices().slice(0, LATEST_NOTICES));

  readonly events = signal<EventItem[]>([]);
  readonly eventsLoading = signal(true);
  readonly eventsError = signal<unknown>(null);
  readonly upcomingEvents = computed(() => {
    const now = Date.now();
    return this.events()
      .filter((row) => new Date(row.startAt).getTime() >= now)
      .slice(0, UPCOMING_EVENTS);
  });

  readonly helpline = this.helplineService.helpline;
  readonly call = computed(() => describePhone(this.helpline().phone));
  readonly whatsapp = computed(() => describePhone(this.helpline().whatsapp));

  constructor() {
    this.publicStats
      .getStats()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (stats) =>
          this.stats.set({
            pendingCount: stats.pendingCount || 0,
            approvedCount: stats.approvedCount || 0,
            monthlySubscriptionTotal: stats.monthlySubscriptionTotal || 0,
          }),
        // The stat card is informational; it keeps showing zeros on failure.
        error: () => this.stats.set(ZERO_STATS),
      });
    this.helplineService.ensureLoaded();
    this.loadNotices();
    this.loadEvents();
  }

  loadNotices(): void {
    this.noticesLoading.set(true);
    this.noticesError.set(null);
    this.content
      .listNotices()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (rows) => {
          this.notices.set(rows);
          this.noticesLoading.set(false);
        },
        error: (err: unknown) => {
          this.noticesError.set(err ?? true);
          this.noticesLoading.set(false);
        },
      });
  }

  loadEvents(): void {
    this.eventsLoading.set(true);
    this.eventsError.set(null);
    this.content
      .listEvents()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (rows) => {
          this.events.set(rows);
          this.eventsLoading.set(false);
        },
        error: (err: unknown) => {
          this.eventsError.set(err ?? true);
          this.eventsLoading.set(false);
        },
      });
  }
}
