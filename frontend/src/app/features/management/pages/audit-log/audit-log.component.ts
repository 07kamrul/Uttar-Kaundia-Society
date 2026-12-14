import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  computed,
  inject,
  signal,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormsModule } from '@angular/forms';
import { TranslatePipe } from '@ngx-translate/core';
import type { AuditLogEntry } from '../../../../core/models/admin.model';
import { AdminService } from '../../../../core/services/admin.service';
import { RbacService } from '../../../../core/services/rbac.service';
import { DatePickerComponent } from '../../../../shared/date-picker/date-picker.component';
import { EmptyStateComponent } from '../../../../shared/empty-state/empty-state.component';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { BnDatePipe, BnNumberPipe } from '../../../../shared/pipes/bn-pipes';
import { BnTimePipe } from '../../../../shared/date-block/bn-time.pipe';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';
import {
  type AuditFilters,
  EMPTY_FILTERS,
  type DetailPair,
  actionVerb,
  filterEntries,
  parseDetail,
} from './audit-log.util';

const PAGE_SIZES: readonly number[] = [10, 25, 50];

import { PageHeaderComponent } from '../../../../shared/page-header/page-header.component';
@Component({
  selector: 'app-audit-log',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    PageHeaderComponent,
    BnTimePipe,
    FormsModule,
    TranslatePipe,
    IconComponent,
    DatePickerComponent,
    SectionLoaderComponent,
    EmptyStateComponent,
    BnNumberPipe,
    BnDatePipe,
  ],
  templateUrl: './audit-log.component.html',
  styleUrl: './audit-log.component.scss',
})
export class AuditLogComponent {
  private readonly adminService = inject(AdminService);
  private readonly rbacService = inject(RbacService);
  private readonly destroyRef = inject(DestroyRef);

  readonly pageSizes = PAGE_SIZES;

  readonly entries = signal<readonly AuditLogEntry[]>([]);
  readonly loading = signal(true);
  readonly errorKey = signal<string | null>(null);
  /** admin id -> "Name (role)" for actor resolution. */
  readonly actorNames = signal<ReadonlyMap<string, string>>(new Map());

  readonly filters = signal<AuditFilters>(EMPTY_FILTERS);
  readonly page = signal(1);
  readonly pageSize = signal(25);
  readonly expandedId = signal<string | null>(null);

  readonly distinctActions = computed(() =>
    [...new Set(this.entries().map((e) => e.action))].sort(),
  );
  readonly distinctActors = computed(() =>
    [
      ...new Set(
        this.entries()
          .map((e) => e.actorAdminId)
          .filter((a): a is string => a !== null),
      ),
    ].sort((a, b) => Number(a) - Number(b)),
  );
  readonly distinctEntityTypes = computed(() =>
    [...new Set(this.entries().map((e) => e.entityType))].sort(),
  );

  readonly filtered = computed(() =>
    filterEntries(this.entries(), this.filters(), (id) => this.actorLabel(id)),
  );
  readonly hasActiveFilters = computed(() =>
    Object.values(this.filters()).some((value) => value !== ''),
  );
  readonly total = computed(() => this.filtered().length);
  readonly totalPages = computed(() => Math.max(1, Math.ceil(this.total() / this.pageSize())));
  readonly pageEntries = computed(() => {
    const start = (this.page() - 1) * this.pageSize();
    return this.filtered().slice(start, start + this.pageSize());
  });
  readonly rangeFrom = computed(() =>
    this.total() === 0 ? 0 : (this.page() - 1) * this.pageSize() + 1,
  );
  readonly rangeTo = computed(() => Math.min(this.page() * this.pageSize(), this.total()));

  constructor() {
    this.loadActors();
    this.load();
  }

  private loadActors(): void {
    // Best-effort enrichment; a failure just leaves raw IDs visible.
    this.rbacService
      .listUsers()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (users) =>
          this.actorNames.set(
            new Map(users.map((u) => [String(u.id), u.role ? `${u.name} (${u.role})` : u.name])),
          ),
        error: () => undefined,
      });
  }

  load(): void {
    this.loading.set(true);
    this.errorKey.set(null);
    this.adminService
      .listAuditLog()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (rows) => {
          this.entries.set(rows);
          this.loading.set(false);
        },
        error: () => {
          this.errorKey.set('admin.auditLog.errors.loadFailed');
          this.loading.set(false);
        },
      });
  }

  actorLabel(id: string | null): string {
    if (id === null) return '—';
    return this.actorNames().get(id) ?? `#${id}`;
  }

  setFilter<K extends keyof AuditFilters>(key: K, value: AuditFilters[K]): void {
    this.filters.update((f) => ({ ...f, [key]: value ?? '' }));
    this.page.set(1);
    this.expandedId.set(null);
  }

  clearFilters(): void {
    this.filters.set(EMPTY_FILTERS);
    this.page.set(1);
  }

  setPageSize(size: number | string): void {
    this.pageSize.set(Number(size));
    this.page.set(1);
  }

  prevPage(): void {
    this.page.update((p) => Math.max(1, p - 1));
  }

  nextPage(): void {
    this.page.update((p) => Math.min(this.totalPages(), p + 1));
  }

  actionClass(action: string): string {
    return actionVerb(action);
  }

  isExpanded(entry: AuditLogEntry): boolean {
    return this.expandedId() === entry.id;
  }

  toggleExpanded(entry: AuditLogEntry): void {
    this.expandedId.update((id) => (id === entry.id ? null : entry.id));
  }

  detailPairs(entry: AuditLogEntry): DetailPair[] {
    return parseDetail(entry.detail);
  }
}
