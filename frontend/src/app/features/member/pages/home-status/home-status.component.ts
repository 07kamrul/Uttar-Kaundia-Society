import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  OnInit,
  computed,
  inject,
  signal,
  type WritableSignal,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { RouterLink } from '@angular/router';
import { TranslatePipe, TranslateService } from '@ngx-translate/core';
import type { Observable } from 'rxjs';
import type { EventItem, Notice } from '../../../../core/models/content.model';
import { AuthService } from '../../../../core/services/auth.service';
import { ContentService } from '../../../../core/services/content.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { InstallmentPaymentService } from '../../../../core/services/installment-payment.service';
import { MemberPaymentsService } from '../../../../core/services/member-payments.service';
import { MemberService } from '../../../../core/services/member.service';
import { IconComponent, type IconName } from '../../../../shared/icon/icon.component';
import { BnDatePipe, TakaPipe } from '../../../../shared/pipes/bn-pipes';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';
import { IdCardModalComponent } from '../../components/id-card-modal/id-card-modal.component';

export type NextStep =
  { kind: 'pending' } | { kind: 'needs_dag' } | { kind: 'dues'; amount: number } | { kind: 'ok' };

export interface NextStepInput {
  status: string;
  needsDag: boolean;
  /** Null while the dues are unknown; the card then never claims there are any. */
  totalDue: number | null;
}

/** The single most useful thing for the member to do next, most urgent first. */
export function nextStepOf(input: NextStepInput): NextStep {
  if (input.status === 'pending') return { kind: 'pending' };
  if (input.needsDag) return { kind: 'needs_dag' };
  if (input.totalDue !== null && input.totalDue > 0)
    return { kind: 'dues', amount: input.totalDue };
  return { kind: 'ok' };
}

type LoadState = 'loading' | 'error' | 'ready';

interface Card<T> {
  state: WritableSignal<LoadState>;
  data: WritableSignal<T>;
}

function makeCard<T>(initial: T): Card<T> {
  return { state: signal<LoadState>('loading'), data: signal<T>(initial) };
}

function loadCard<T, R>(
  card: Card<T>,
  source: Observable<R>,
  pick: (value: R) => T,
  destroyRef: DestroyRef,
): void {
  card.state.set('loading');
  source.pipe(takeUntilDestroyed(destroyRef)).subscribe({
    next: (value) => {
      card.data.set(pick(value));
      card.state.set('ready');
    },
    error: () => card.state.set('error'),
  });
}

interface Shortcut {
  id: string;
  labelKey: string;
  icon: IconName;
  /** A route to open, or null for the ID card, which opens as a dialog. */
  route: string | null;
  query?: Record<string, string>;
}

export interface DuesInfo {
  due: number;
  /** Only the merged summary knows these; the old installment endpoint does not. */
  paid: number | null;
  verifying: number;
}

interface ProfileInfo {
  status: string;
  needsDag: boolean;
  name: string;
  memberId: string;
}

const NEXT_STEP_ICONS: Record<NextStep['kind'], IconName> = {
  pending: 'search',
  needs_dag: 'doc',
  dues: 'wallet',
  ok: 'check-circle',
};

const NOON = 12;
const EVENING = 17;

/** "শুভ সকাল" before noon, "শুভ অপরাহ্ন" until five, "শুভ সন্ধ্যা" after. */
export function greetingKeyFor(hour: number): string {
  if (hour < NOON) return 'home.greeting.morning';
  if (hour < EVENING) return 'home.greeting.afternoon';
  return 'home.greeting.evening';
}

/** Notice bodies may carry markup; the card only wants a plain one-line excerpt. */
function excerptOf(body: string | null | undefined): string {
  return (body ?? '')
    .replace(/<[^>]*>/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

const stamp = (n: Notice): number => Date.parse(n.publishAt ?? n.createdAt) || 0;

/**
 * "আমার অবস্থা": the member's home when nav_five_areas is on. A status card
 * with the next step, dues, latest notice, next event, big shortcut buttons.
 * Every card loads on its own, with a skeleton and its own retry.
 */
@Component({
  selector: 'app-home-status',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    RouterLink,
    TranslatePipe,
    TakaPipe,
    BnDatePipe,
    IconComponent,
    SectionLoaderComponent,
    IdCardModalComponent,
  ],
  templateUrl: './home-status.component.html',
  styleUrl: './home-status.component.scss',
})
export class HomeStatusComponent implements OnInit {
  private readonly members = inject(MemberService);
  private readonly merged = inject(MemberPaymentsService);
  private readonly installments = inject(InstallmentPaymentService);
  private readonly content = inject(ContentService);
  private readonly flags = inject(FeatureFlagService);
  private readonly auth = inject(AuthService);
  private readonly translate = inject(TranslateService);
  private readonly destroyRef = inject(DestroyRef);

  readonly profileCard = makeCard<ProfileInfo | null>(null);
  readonly duesCard = makeCard<DuesInfo>({ due: 0, paid: null, verifying: 0 });
  readonly noticeCard = makeCard<Notice | null>(null);
  readonly eventCard = makeCard<EventItem | null>(null);

  readonly payRoute = this.flags.isEnabled('pay_merged_page') ? '/payments' : '/installments';
  readonly payQuery = { pay: '1' };

  readonly greetingKey = greetingKeyFor(new Date().getHours());
  readonly isIdCardOpen = signal(false);
  readonly nextStepIcons = NEXT_STEP_ICONS;
  readonly shortcuts: readonly Shortcut[] = [
    {
      id: 'pay',
      labelKey: 'member.payments.payNow',
      icon: 'wallet',
      route: this.payRoute,
      query: this.payQuery,
    },
    { id: 'id-card', labelKey: 'idCard.button', icon: 'id-card', route: null },
    { id: 'my-land', labelKey: 'nav.myLand', icon: 'layers', route: '/my-land' },
    // The plot map route is guarded by boundary.view; never offer a tile that ends on 403.
    ...(this.auth.hasPermission('boundary.view')
      ? [{ id: 'plot-map', labelKey: 'nav.plotMap', icon: 'map' as IconName, route: '/plot-map' }]
      : []),
    { id: 'complaints', labelKey: 'home.tiles.complaints', icon: 'alert', route: '/complaints' },
    {
      id: 'resolutions',
      labelKey: 'home.tiles.resolutions',
      icon: 'doc',
      route: '/resolution-book',
    },
  ];

  readonly noticeExcerpt = computed(() => excerptOf(this.noticeCard.data()?.body));

  /** Day number and month name for the event's calendar block, in the current language. */
  readonly eventDate = computed(() => {
    const event = this.eventCard.data();
    if (!event) return null;
    const date = new Date(event.startAt);
    if (Number.isNaN(date.getTime())) return null;
    const locale = this.translate.currentLang() === 'en' ? 'en-GB' : 'bn-BD';
    return {
      day: new Intl.DateTimeFormat(locale, { day: 'numeric' }).format(date),
      month: new Intl.DateTimeFormat(locale, { month: 'long' }).format(date),
      time: new Intl.DateTimeFormat(locale, { hour: 'numeric', minute: '2-digit' }).format(date),
    };
  });

  /** The status card needs both the profile and the dues; it stays in its own loading/error state until then. */
  readonly nextStep = computed<NextStep | null>(() => {
    const profile = this.profileCard.data();
    if (this.profileCard.state() !== 'ready' || !profile) return null;
    return nextStepOf({
      status: profile.status,
      needsDag: profile.needsDag,
      totalDue: this.duesCard.state() === 'ready' ? this.duesCard.data().due : null,
    });
  });

  ngOnInit(): void {
    this.loadProfile();
    this.loadDues();
    this.loadNotice();
    this.loadEvent();
  }

  loadProfile(): void {
    loadCard(
      this.profileCard,
      this.members.getProfile(),
      (p) => ({
        status: p.status,
        // The server decides; older servers do not send it, so derive it from the properties.
        needsDag: p.needsDag ?? p.properties.some((prop) => !prop.dagNoCs && !prop.dagNoRs),
        name: p.fullName,
        memberId: p.memberId,
      }),
      this.destroyRef,
    );
  }

  loadDues(): void {
    if (this.flags.isEnabled('pay_merged_page')) {
      loadCard(
        this.duesCard,
        this.merged.summary(),
        (s) => ({
          due: s.totalDue,
          paid: s.totalPaid,
          verifying: s.pendingCount > 0 ? s.pendingAmount : 0,
        }),
        this.destroyRef,
      );
    } else {
      loadCard(
        this.duesCard,
        this.installments.getPayable(),
        (s) => ({ due: s.totalDue, paid: null, verifying: 0 }),
        this.destroyRef,
      );
    }
  }

  loadNotice(): void {
    loadCard(
      this.noticeCard,
      this.content.listNotices(),
      (list) => (list.length === 0 ? null : [...list].sort((a, b) => stamp(b) - stamp(a))[0]),
      this.destroyRef,
    );
  }

  loadEvent(): void {
    const now = Date.now();
    loadCard(
      this.eventCard,
      this.content.listEvents(),
      (list) => {
        const upcoming = list
          .filter((e) => Date.parse(e.startAt) >= now)
          .sort((a, b) => Date.parse(a.startAt) - Date.parse(b.startAt));
        return upcoming[0] ?? null;
      },
      this.destroyRef,
    );
  }
}
