import { DatePipe } from '@angular/common';
import { ChangeDetectionStrategy, ChangeDetectorRef, Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { TranslatePipe, TranslateService } from '@ngx-translate/core';
import { AdminService, type EventInput } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import type { ConfigListItem } from '../../../../core/models/admin.model';
import { toDatetimeLocal, toIso, type EventItem } from '../../../../core/models/content.model';
import { ConfirmModalComponent } from '../../../../shared/confirm-modal/confirm-modal.component';
import { DatePickerComponent } from '../../../../shared/date-picker/date-picker.component';
import { TimePickerComponent } from '../../../../shared/time-picker/time-picker.component';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { PageHeaderComponent } from '../../../../shared/page-header/page-header.component';
import { StatusPillComponent } from '../../../../shared/status-pill/status-pill.component';

const MANAGE_NOTICES = 'manage_notices';

export type EventStatusFilter = 'all' | 'published' | 'draft';

@Component({
  selector: 'app-events',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    FormsModule,
    TranslatePipe,
    ConfirmModalComponent,
    DatePipe,
    DatePickerComponent,
    TimePickerComponent,
    IconComponent,
    SectionLoaderComponent,
    PageHeaderComponent,
    StatusPillComponent,
  ],
  templateUrl: './events.component.html',
  styleUrl: './events.component.scss',
})
export class EventsComponent implements OnInit {
  events: EventItem[] = [];
  categories: ConfigListItem[] = [];
  loading = true;
  error = '';

  statusFilter: EventStatusFilter = 'all';
  categoryFilter = '';
  readonly statusFilters: EventStatusFilter[] = ['all', 'published', 'draft'];

  formOpen = false;
  editingId: string | null = null;
  formTitle = '';
  formDescription = '';
  formLocation = '';
  formCategoryId = '';
  /** Date/time parts of "Starts", driven by app-date-picker / app-time-picker. */
  formStartDate = '';
  formStartTime = '';
  /** Date/time parts of "Ends". */
  formEndDate = '';
  formEndTime = '';
  formPublished = false;
  formMembersOnly = false;
  saving = false;
  saveError = '';

  deleteTarget: EventItem | null = null;
  deleting = false;
  togglingId: string | null = null;

  constructor(
    private adminService: AdminService,
    public auth: AuthService,
    private cdr: ChangeDetectorRef,
    private translate: TranslateService,
  ) {}

  ngOnInit(): void {
    this.adminService.listConfigListItems('event_category').subscribe({
      next: (items) => {
        this.categories = items.filter((item) => item.isActive);
        this.cdr.markForCheck();
      },
      error: () => {
        // Categories are only decoration on this screen; the list still loads.
      },
    });
    this.load();
  }

  load(silent = false): void {
    if (!silent) this.loading = true;
    this.error = '';
    this.adminService
      .listEvents({
        published: this.statusFilter === 'all' ? undefined : this.statusFilter === 'published',
        categoryId: this.categoryFilter || undefined,
      })
      .subscribe({
        next: (rows) => {
          this.events = rows;
          this.loading = false;
          this.cdr.markForCheck();
        },
        error: () => {
          this.error = this.translate.instant('admin.events.errors.loadFailed');
          this.loading = false;
          this.cdr.markForCheck();
        },
      });
  }

  setStatusFilter(filter: EventStatusFilter): void {
    this.statusFilter = filter;
    this.load();
  }

  onCategoryFilter(): void {
    this.load();
  }

  categoryLabel(categoryId: string | null): string {
    if (!categoryId) return '—';
    return this.categories.find((item) => item.id === categoryId)?.label ?? '—';
  }

  private get formStartAt(): string {
    if (!this.formStartDate) return '';
    return `${this.formStartDate}T${this.formStartTime || '00:00'}`;
  }

  private get formEndAt(): string {
    if (!this.formEndDate) return '';
    return `${this.formEndDate}T${this.formEndTime || '00:00'}`;
  }

  get isEndBeforeStart(): boolean {
    if (!this.formStartAt || !this.formEndAt) return false;
    const start = toIso(this.formStartAt);
    const end = toIso(this.formEndAt);
    if (!start || !end) return false;
    return new Date(end).getTime() <= new Date(start).getTime();
  }

  get isFormValid(): boolean {
    return !!this.formTitle.trim() && !!this.formStartDate && !this.isEndBeforeStart;
  }

  openCreate(): void {
    if (!this.auth.hasPermission(MANAGE_NOTICES)) return;
    this.editingId = null;
    this.formTitle = '';
    this.formDescription = '';
    this.formLocation = '';
    this.formCategoryId = '';
    this.formStartDate = '';
    this.formStartTime = '';
    this.formEndDate = '';
    this.formEndTime = '';
    this.formPublished = false;
    this.formMembersOnly = false;
    this.saveError = '';
    this.formOpen = true;
  }

  edit(event: EventItem): void {
    if (!this.auth.hasPermission(MANAGE_NOTICES)) return;
    this.editingId = event.id;
    this.formTitle = event.title;
    this.formDescription = event.description ?? '';
    this.formLocation = event.location ?? '';
    this.formCategoryId = event.categoryId ?? '';
    const [startDate, startTime] = toDatetimeLocal(event.startAt).split('T');
    this.formStartDate = startDate ?? '';
    this.formStartTime = startTime ?? '';
    const [endDate, endTime] = toDatetimeLocal(event.endAt).split('T');
    this.formEndDate = endDate ?? '';
    this.formEndTime = endTime ?? '';
    this.formPublished = event.isPublished;
    this.formMembersOnly = event.isMembersOnly;
    this.saveError = '';
    this.formOpen = true;
  }

  cancelForm(): void {
    this.formOpen = false;
    this.editingId = null;
    this.saveError = '';
  }

  save(): void {
    if (!this.auth.hasPermission(MANAGE_NOTICES)) return;
    if (!this.isFormValid) return;

    const payload: EventInput = {
      title: this.formTitle.trim(),
      description: this.formDescription.trim() || null,
      location: this.formLocation.trim() || null,
      categoryId: this.formCategoryId || null,
      startAt: toIso(this.formStartAt),
      endAt: this.formEndAt ? toIso(this.formEndAt) : null,
      isPublished: this.formPublished,
      isMembersOnly: this.formMembersOnly,
    };

    this.saving = true;
    this.saveError = '';
    const request =
      this.editingId === null
        ? this.adminService.createEvent(payload)
        : this.adminService.updateEvent(this.editingId, payload);

    request.subscribe({
      next: () => {
        this.saving = false;
        this.formOpen = false;
        this.editingId = null;
        this.load(true);
      },
      error: (err) => {
        this.saveError =
          err?.error?.detail ?? this.translate.instant('admin.events.errors.saveFailed');
        this.saving = false;
        this.cdr.markForCheck();
      },
    });
  }

  togglePublished(event: EventItem): void {
    if (!this.auth.hasPermission(MANAGE_NOTICES)) return;
    this.togglingId = event.id;
    this.adminService
      .updateEvent(event.id, {
        title: event.title,
        description: event.description,
        location: event.location,
        categoryId: event.categoryId,
        startAt: event.startAt,
        endAt: event.endAt,
        isPublished: !event.isPublished,
        isMembersOnly: event.isMembersOnly,
      })
      .subscribe({
        next: () => {
          this.togglingId = null;
          this.load(true);
        },
        error: () => {
          this.error = this.translate.instant('admin.events.errors.saveFailed');
          this.togglingId = null;
          this.cdr.markForCheck();
        },
      });
  }

  askDelete(event: EventItem): void {
    if (!this.auth.hasPermission(MANAGE_NOTICES)) return;
    this.deleteTarget = event;
  }

  confirmDelete(): void {
    if (!this.deleteTarget) return;
    this.deleting = true;
    this.adminService.deleteEvent(this.deleteTarget.id).subscribe({
      next: () => {
        this.events = this.events.filter((row) => row.id !== this.deleteTarget!.id);
        if (this.editingId === this.deleteTarget!.id) this.cancelForm();
        this.deleteTarget = null;
        this.deleting = false;
        this.cdr.markForCheck();
      },
      error: () => {
        this.error = this.translate.instant('admin.events.errors.deleteFailed');
        this.deleteTarget = null;
        this.deleting = false;
        this.cdr.markForCheck();
      },
    });
  }
}
