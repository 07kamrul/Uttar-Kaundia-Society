import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  computed,
  inject,
  signal,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { Router } from '@angular/router';
import { TranslatePipe, TranslateService } from '@ngx-translate/core';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { QueueSearchComponent } from '../../../../shared/queue-search/queue-search.component';
import type { Member, SubmissionStatus } from '../../../../core/models/admin.model';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { MemberDetailDrawerComponent } from './member-detail-drawer/member-detail-drawer.component';
import { ConfirmModalComponent } from '../../../../shared/confirm-modal/confirm-modal.component';
import { PhoneLinkComponent } from '../../../../shared/phone/phone-link.component';
import { EmptyStateComponent } from '../../../../shared/empty-state/empty-state.component';
import { BnNumberPipe } from '../../../../shared/pipes/bn-pipes';

export type MemberStatusFilter = 'all' | SubmissionStatus;

const STATUS_FILTERS: readonly MemberStatusFilter[] = ['all', 'approved', 'pending', 'rejected'];
/** Rows per page; the list endpoint returns every member, so paging is client-side. */
const PAGE_SIZE = 20;

import { PageHeaderComponent } from '../../../../shared/page-header/page-header.component';
import {
  StatusPillComponent,
  type PillTone,
} from '../../../../shared/status-pill/status-pill.component';
@Component({
  selector: 'app-members-list',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    StatusPillComponent,
    PageHeaderComponent,
    EmptyStateComponent,
    IconComponent,
    ConfirmModalComponent,
    MemberDetailDrawerComponent,
    TranslatePipe,
    SectionLoaderComponent,
    PhoneLinkComponent,
    QueueSearchComponent,
    BnNumberPipe,
  ],
  templateUrl: './members-list.component.html',
  styleUrl: './members-list.component.scss',
})
export class MembersListComponent {
  private readonly adminService = inject(AdminService);
  private readonly router = inject(Router);
  private readonly translate = inject(TranslateService);
  private readonly destroyRef = inject(DestroyRef);
  readonly auth = inject(AuthService);

  /** admin_console: search by name, mobile or member ID. */
  readonly searchOn = inject(FeatureFlagService).isEnabled('admin_console');
  readonly statusFilters = STATUS_FILTERS;

  private searchTerm = '';
  readonly members = signal<Member[]>([]);
  readonly loading = signal(true);
  readonly loadFailed = signal(false);
  readonly error = signal('');
  readonly success = signal('');
  readonly deleteTarget = signal<Member | null>(null);
  readonly deleting = signal(false);
  readonly resetTarget = signal<Member | null>(null);
  readonly resetting = signal(false);
  readonly viewMemberId = signal<string | null>(null);

  readonly statusFilter = signal<MemberStatusFilter>('all');
  readonly dueOnly = signal(false);
  readonly page = signal(1);

  readonly filtered = computed(() => {
    const status = this.statusFilter();
    const dueOnly = this.dueOnly();
    return this.members().filter(
      (m) =>
        (status === 'all' || m.status === status) &&
        (!dueOnly || (m.status === 'approved' && m.dueInstallments > 0)),
    );
  });
  readonly pageCount = computed(() => Math.max(1, Math.ceil(this.filtered().length / PAGE_SIZE)));
  readonly pageRows = computed(() => {
    const start = (this.page() - 1) * PAGE_SIZE;
    return this.filtered().slice(start, start + PAGE_SIZE);
  });
  readonly rangeStart = computed(() =>
    this.filtered().length === 0 ? 0 : (this.page() - 1) * PAGE_SIZE + 1,
  );
  readonly rangeEnd = computed(() => Math.min(this.page() * PAGE_SIZE, this.filtered().length));

  constructor() {
    this.load();
  }

  load(): void {
    this.loading.set(true);
    this.loadFailed.set(false);
    this.error.set('');
    this.adminService
      .listMembers(this.searchTerm || undefined)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (data) => {
          this.members.set(data);
          this.page.set(1);
          this.loading.set(false);
        },
        error: () => {
          this.loadFailed.set(true);
          this.error.set(this.translate.instant('admin.membersList.errors.loadFailed'));
          this.loading.set(false);
        },
      });
  }

  onSearch(term: string): void {
    this.searchTerm = term;
    this.load();
  }

  setStatus(status: MemberStatusFilter): void {
    this.statusFilter.set(status);
    this.page.set(1);
  }

  toggleDueOnly(): void {
    this.dueOnly.update((on) => !on);
    this.page.set(1);
  }

  goToPage(delta: number): void {
    const next = this.page() + delta;
    if (next < 1 || next > this.pageCount()) return;
    this.page.set(next);
  }

  /** Presentation only: membership status → stitch v3 pill tone. */
  pillTone(status: string): PillTone {
    if (status === 'approved') return 'success';
    if (status === 'rejected') return 'error';
    if (status === 'pending') return 'warning';
    return 'neutral';
  }

  statusLabel(status: string): string {
    return this.translate.instant(`admin.statusLabels.${status}`);
  }

  filterLabelKey(filter: MemberStatusFilter): string {
    return filter === 'all' ? 'admin.membersList.filters.all' : `admin.statusLabels.${filter}`;
  }

  viewDetails(member: Member): void {
    this.viewMemberId.set(member.id);
  }

  closeDetails(): void {
    this.viewMemberId.set(null);
  }

  viewContributions(memberId: string): void {
    this.closeDetails();
    this.router.navigate(['/installments-management'], { queryParams: { memberId } });
  }

  askDelete(member: Member): void {
    if (!this.auth.hasPermission('member.manage')) return;
    this.success.set('');
    this.deleteTarget.set(member);
  }

  confirmDelete(): void {
    const target = this.deleteTarget();
    if (!target) return;
    this.deleting.set(true);
    this.adminService
      .deleteMember(target.id)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: () => {
          this.members.update((rows) => rows.filter((m) => m.id !== target.id));
          this.page.update((p) => Math.min(p, this.pageCount()));
          this.deleteTarget.set(null);
          this.deleting.set(false);
        },
        error: () => {
          this.error.set(this.translate.instant('admin.membersList.errors.deleteFailed'));
          this.deleteTarget.set(null);
          this.deleting.set(false);
        },
      });
  }

  askResetPassword(member: Member): void {
    if (!this.auth.hasPermission('member.manage')) return;
    this.success.set('');
    this.resetTarget.set(member);
  }

  confirmResetPassword(): void {
    const target = this.resetTarget();
    if (!target) return;
    this.resetting.set(true);
    this.adminService
      .resetMemberPassword(target.id)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: ({ email_sent, temporary_password }) => {
          this.success.set(
            this.translate.instant(
              email_sent
                ? 'admin.membersList.resetModal.successMessage'
                : 'admin.membersList.resetModal.successNoEmail',
              { name: target.fullName, password: temporary_password ?? '' },
            ),
          );
          this.resetTarget.set(null);
          this.resetting.set(false);
        },
        error: () => {
          this.error.set(this.translate.instant('admin.membersList.errors.resetFailed'));
          this.resetTarget.set(null);
          this.resetting.set(false);
        },
      });
  }
}
