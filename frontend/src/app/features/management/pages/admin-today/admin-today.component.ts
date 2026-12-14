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
import { NgTemplateOutlet } from '@angular/common';
import { RouterLink } from '@angular/router';
import { TranslatePipe } from '@ngx-translate/core';
import { AdminTodayService, type AdminToday } from '../../../../core/services/admin-today.service';
import { IconComponent, type IconName } from '../../../../shared/icon/icon.component';
import { BnDatePipe, BnNumberPipe } from '../../../../shared/pipes/bn-pipes';
import { BnTimePipe } from '../../../../shared/date-block/bn-time.pipe';
import { EmptyStateComponent } from '../../../../shared/empty-state/empty-state.component';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';

export interface TodayCard {
  key: string;
  labelKey: string;
  icon: IconName;
  count: number;
  link: string;
  query?: Record<string, string>;
  /** Late work: shown in red with the words "দেরি হয়েছে". */
  overdue?: number;
  dueSoon?: number;
  /** Short parts under the big count, e.g. "নতুন নিবন্ধন ৪ · সদস্যপদের আবেদন ২". */
  breakdown?: TodayBreakdown[];
  /** One-line description when there is no breakdown. */
  hintKey?: string;
}

export interface TodayBreakdown {
  key: string;
  count: number;
}

const BREAKDOWN = 'adminConsole.today.breakdown';

/** Parts with a known (non-null) count; zero parts are kept out of the line. */
function parts(entries: readonly [string, number | null][]): TodayBreakdown[] {
  return entries
    .filter((e): e is [string, number] => e[1] !== null && e[1] > 0)
    .map(([key, count]) => ({ key: `${BREAKDOWN}.${key}`, count }));
}

/** One card per section the admin may see (null sections are skipped), in working order. */
export function todayCards(today: AdminToday): TodayCard[] {
  const cards: TodayCard[] = [];
  const a = today.applications;
  if (a) {
    cards.push({
      key: 'applications',
      labelKey: 'adminConsole.today.applications',
      icon: 'inbox',
      count: a.total,
      link: '/applications',
      query: { tab: a.registrationsPending !== null ? 'registrations' : 'membership' },
      breakdown: parts([
        ['registrations', a.registrationsPending],
        ['membership', a.membershipApplicationsOpen],
      ]),
    });
  }
  if (today.needsDag !== null) {
    cards.push({
      key: 'needs-dag',
      labelKey: 'adminConsole.today.needsDag',
      icon: 'alert',
      count: today.needsDag,
      link: '/submissions',
      query: { needs_dag: '1' },
      hintKey: 'adminConsole.today.hint.needsDag',
    });
  }
  const p = today.paymentVerifications;
  if (p) {
    cards.push({
      key: 'payments',
      labelKey: 'adminConsole.today.payments',
      icon: 'wallet',
      count: p.total,
      link: '/payment-verifications',
      query: { status: 'pending' },
      breakdown: parts([
        ['installment', p.installment],
        ['costShare', p.costShare],
        ['otherFee', p.otherFee],
      ]),
    });
  }
  const c = today.complaints;
  if (c) {
    cards.push({
      key: 'complaints',
      labelKey: 'adminConsole.today.complaints',
      icon: 'shield',
      count: c.open,
      link: '/complaints-admin',
      query: { sla: 'overdue' },
      overdue: c.overdue,
      dueSoon: c.dueSoon,
    });
  }
  if (today.propertyRequests) {
    cards.push({
      key: 'property-requests',
      labelKey: 'adminConsole.today.propertyRequests',
      icon: 'doc',
      count: today.propertyRequests.pending,
      link: '/property-requests',
    });
  }
  if (today.boundaries) {
    cards.push({
      key: 'boundaries',
      labelKey: 'adminConsole.today.boundaries',
      icon: 'pin',
      count: today.boundaries.pending,
      link: '/plot-boundaries',
    });
  }
  const t = today.committeeTerms;
  if (t) {
    cards.push({
      key: 'committee-terms',
      labelKey: 'adminConsole.today.committeeTerms',
      icon: 'users',
      count: t.expiringSoon + t.expired,
      link: '/committee-registry',
      overdue: t.expired,
      breakdown: parts([['expiringSoon', t.expiringSoon]]),
    });
  }
  if (today.phoneFixes) {
    cards.push({
      key: 'phone-fixes',
      labelKey: 'adminConsole.today.phoneFixes',
      icon: 'user',
      count: today.phoneFixes.open,
      link: '/phone-fixes',
    });
  }
  return cards;
}

/** 0 = has late work, 1 = has waiting work, 2 = nothing left. */
function urgency(card: TodayCard): number {
  if (card.overdue) return 0;
  return card.count > 0 ? 1 : 2;
}

/**
 * Late work first (most late on top), then waiting queues, then finished ones.
 * Ties keep the working order of {@link todayCards}. Returns a new array.
 */
export function sortTodayCards(cards: readonly TodayCard[]): TodayCard[] {
  return cards
    .map((card, index) => ({ card, index }))
    .sort(
      (a, b) =>
        urgency(a.card) - urgency(b.card) ||
        (b.card.overdue ?? 0) - (a.card.overdue ?? 0) ||
        a.index - b.index,
    )
    .map((entry) => entry.card);
}

type LoadState = 'loading' | 'error' | 'ready';

/** "আজকের কাজ": what is waiting for this admin today (admin_console). */
import { PageHeaderComponent } from '../../../../shared/page-header/page-header.component';
@Component({
  selector: 'app-admin-today',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    PageHeaderComponent,
    NgTemplateOutlet,
    RouterLink,
    TranslatePipe,
    BnNumberPipe,
    BnDatePipe,
    BnTimePipe,
    IconComponent,
    SectionLoaderComponent,
    EmptyStateComponent,
  ],
  templateUrl: './admin-today.component.html',
  styleUrl: './admin-today.component.scss',
})
export class AdminTodayComponent implements OnInit {
  private readonly service = inject(AdminTodayService);
  private readonly destroyRef = inject(DestroyRef);
  readonly state = signal<LoadState>('loading');
  private readonly today = signal<AdminToday | null>(null);
  readonly asOf = computed(() => this.today()?.asOf ?? null);
  readonly cards = computed(() => {
    const today = this.today();
    return today ? sortTodayCards(todayCards(today)) : [];
  });
  /** Nothing is waiting: every shown count (and late count) is zero. */
  readonly isEmpty = computed(() => this.cards().every((c) => c.count === 0 && !c.overdue));

  ngOnInit(): void {
    this.load();
  }

  load(): void {
    this.state.set('loading');
    this.service
      .today()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (today) => {
          this.today.set(today);
          this.state.set('ready');
        },
        error: () => this.state.set('error'),
      });
  }
}
