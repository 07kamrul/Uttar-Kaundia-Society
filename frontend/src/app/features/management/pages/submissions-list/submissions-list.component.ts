import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  OnInit,
  computed,
  inject,
  input,
  signal,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { TranslatePipe } from '@ngx-translate/core';
import { AdminService } from '../../../../core/services/admin.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { QueueSearchComponent } from '../../../../shared/queue-search/queue-search.component';
import type { SubmissionStatus, SubmissionSummary } from '../../../../core/models/admin.model';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { PhoneLinkComponent } from '../../../../shared/phone/phone-link.component';
import { EmptyStateComponent } from '../../../../shared/empty-state/empty-state.component';
import { LoadErrorComponent } from '../../../../shared/load-error/load-error.component';
import { BnDatePipe, BnNumberPipe } from '../../../../shared/pipes/bn-pipes';

export type QueueSort = 'oldest' | 'newest';
type StatusFilter = SubmissionStatus | '';

const DAY_MS = 24 * 60 * 60 * 1000;

/** Whole days since the application was submitted (never negative). */
export function waitingDays(createdAt: string, now: Date = new Date()): number {
  const created = new Date(createdAt).getTime();
  if (Number.isNaN(created)) return 0;
  return Math.max(0, Math.floor((now.getTime() - created) / DAY_MS));
}

/** A new, sorted copy: oldest first puts the longest-waiting applicant on top. */
export function sortSubmissions(
  rows: readonly SubmissionSummary[],
  sort: QueueSort,
): SubmissionSummary[] {
  const dir = sort === 'oldest' ? 1 : -1;
  return [...rows].sort(
    (a, b) => dir * (new Date(a.createdAt).getTime() - new Date(b.createdAt).getTime()),
  );
}

import { PageHeaderComponent } from '../../../../shared/page-header/page-header.component';
import { StatusPillComponent } from '../../../../shared/status-pill/status-pill.component';
@Component({
  selector: 'app-submissions-list',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    StatusPillComponent,
    PageHeaderComponent,
    EmptyStateComponent,
    LoadErrorComponent,
    RouterLink,
    IconComponent,
    TranslatePipe,
    SectionLoaderComponent,
    PhoneLinkComponent,
    QueueSearchComponent,
    BnDatePipe,
    BnNumberPipe,
  ],
  templateUrl: './submissions-list.component.html',
  styleUrl: './submissions-list.component.scss',
})
export class SubmissionsListComponent implements OnInit {
  private readonly adminService = inject(AdminService);
  private readonly flags = inject(FeatureFlagService);
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);
  private readonly destroyRef = inject(DestroyRef);

  /** Inside the "আবেদন" page the page owns the title, so the list hides its own. */
  readonly embedded = input(false);

  /** admin_console: search box and the "needs a dag" shortcut from আজকের কাজ. */
  readonly searchOn = this.flags.isEnabled('admin_console');
  private readonly needsDagOnly =
    this.searchOn && this.route.snapshot.queryParamMap.get('needs_dag') === '1';
  private searchTerm = '';

  /** Chip order follows the review flow: waiting, returned, approved, then all. */
  readonly statuses: readonly StatusFilter[] = ['pending', 'rejected', 'approved', ''];
  readonly statusFilter = signal<StatusFilter>('pending');
  readonly sort = signal<QueueSort>('oldest');
  readonly loading = signal(false);
  readonly error = signal<unknown>(null);
  private readonly rows = signal<SubmissionSummary[]>([]);
  readonly submissions = computed(() => sortSubmissions(this.rows(), this.sort()));

  ngOnInit(): void {
    this.load();
  }

  load(): void {
    this.loading.set(true);
    this.error.set(null);
    this.adminService
      .listSubmissions(this.statusFilter() || undefined, this.searchTerm || undefined)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (data) => {
          this.rows.set(this.needsDagOnly ? data.filter((s) => s.needsDag) : data);
          this.loading.set(false);
        },
        error: (err: unknown) => {
          this.error.set(err ?? true);
          this.loading.set(false);
        },
      });
  }

  referenceFor(submission: SubmissionSummary): string {
    const year = new Date(submission.createdAt).getFullYear() || new Date().getFullYear();
    return `REF-${year}-${submission.id.padStart(4, '0')}`;
  }

  waitingFor(submission: SubmissionSummary): number {
    return waitingDays(submission.createdAt);
  }

  emptyKey(): string {
    return this.statusFilter() === 'pending'
      ? 'admin.submissionsList.emptyPending'
      : 'admin.submissionsList.noSubmissions';
  }

  onSearch(term: string): void {
    this.searchTerm = term;
    this.load();
  }

  setStatus(status: StatusFilter): void {
    if (status === this.statusFilter()) return;
    this.statusFilter.set(status);
    this.load();
  }

  onSortChange(event: Event): void {
    this.sort.set((event.target as HTMLSelectElement).value as QueueSort);
  }

  open(submission: SubmissionSummary): void {
    void this.router.navigate(['/submissions', submission.id]);
  }
}
