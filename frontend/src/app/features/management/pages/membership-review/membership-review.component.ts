import {
  ChangeDetectionStrategy,
  Component,
  OnInit,
  computed,
  inject,
  signal,
} from '@angular/core';
import { DatePipe } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { TranslatePipe } from '@ngx-translate/core';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';
import {
  GovernanceService,
  MembershipApplication,
  SlaInfo,
} from '../../../../core/services/governance.service';
import { PhoneLinkComponent } from '../../../../shared/phone/phone-link.component';
import { AdminService } from '../../../../core/services/admin.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { QueueSearchComponent } from '../../../../shared/queue-search/queue-search.component';
import { ReasonPickerComponent } from '../../../../shared/reason-picker/reason-picker.component';
import { REASON_CATEGORY } from '../../../../shared/reason-picker/reject-reasons';

function saveBlob(blob: Blob, filename: string): void {
  const url = URL.createObjectURL(blob);
  const anchor = document.createElement('a');
  anchor.href = url;
  anchor.download = filename;
  document.body.appendChild(anchor);
  anchor.click();
  anchor.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

import {
  StatusPillComponent,
  type PillTone,
} from '../../../../shared/status-pill/status-pill.component';
@Component({
  selector: 'app-membership-review',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    StatusPillComponent,
    TranslatePipe,
    DatePipe,
    FormsModule,
    IconComponent,
    SectionLoaderComponent,
    PhoneLinkComponent,
    QueueSearchComponent,
    ReasonPickerComponent,
  ],
  template: `
    <div class="page-container">
      <header class="page-header">
        <h1><app-icon name="id-card" /> {{ 'membershipReview.title' | translate }}</h1>
      </header>

      @if (consoleOn) {
        <app-queue-search (search)="onSearch($event)" />
      }

      <div class="filters mr-filters">
        @for (option of statusFilters; track option) {
          <button
            type="button"
            class="tab mr-chip"
            [class.active]="filter() === option"
            [attr.aria-pressed]="filter() === option"
            [disabled]="loading()"
            (click)="filter.set(option); load()"
          >
            {{ 'membershipReview.filters.' + option | translate }}
          </button>
        }
      </div>

      @if (loading()) {
        <div class="card"><app-section-loader [count]="4" /></div>
      } @else if (applications().length === 0) {
        <div class="card">
          <div class="ds-empty">{{ 'membershipReview.empty' | translate }}</div>
        </div>
      } @else {
        <div class="data-table data-table-cards">
          <table>
            <caption class="sr-only">
              {{
                'membershipReview.title' | translate
              }}
            </caption>
            <thead>
              <tr>
                <th>{{ 'membershipReview.no' | translate }}</th>
                <th>{{ 'membershipReview.applicant' | translate }}</th>
                <th>{{ 'membershipReview.status' | translate }}</th>
                <th>{{ 'membershipReview.sla' | translate }}</th>
                <th>{{ 'common.actions' | translate }}</th>
              </tr>
            </thead>
            <tbody>
              @for (app of applications(); track app.id) {
                <tr
                  [class.overdue]="
                    app.sla.state === 'overdue' &&
                    app.status !== 'approved' &&
                    app.status !== 'rejected'
                  "
                >
                  <td class="mr-num" [attr.data-label]="'membershipReview.no' | translate">
                    {{ app.application_no }}
                  </td>
                  <td [attr.data-label]="'membershipReview.applicant' | translate">
                    {{ app.full_name }}<br /><span class="muted"
                      ><app-phone-link [value]="app.mobile"
                    /></span>
                  </td>
                  <td [attr.data-label]="'membershipReview.status' | translate">
                    <app-status-pill
                      [labelKey]="'membershipGov.statuses.' + app.status"
                      [tone]="pillTone(app.status)"
                    />
                  </td>
                  <td [attr.data-label]="'membershipReview.sla' | translate">
                    <span class="ds-badge" [attr.data-tone]="slaTone(app.sla)">{{
                      ('complaintsAdmin.sla.' + app.sla.state | translate) +
                        ' (' +
                        app.sla.days_remaining +
                        ')'
                    }}</span>
                  </td>
                  <td [attr.data-label]="'common.actions' | translate">
                    <button type="button" class="btn-secondary" (click)="toggleDetail(app.id)">
                      {{ 'membershipReview.details' | translate }}
                    </button>
                  </td>
                </tr>
                @if (openId() === app.id) {
                  <tr class="detail-row">
                    <td colspan="5">
                      <p>
                        <strong>{{ 'membershipReview.father' | translate }}:</strong>
                        {{ app.father_name }} ·
                        <strong>{{ 'membershipReview.mother' | translate }}:</strong>
                        {{ app.mother_name }}
                      </p>
                      <p>
                        <strong>{{ 'membershipReview.email' | translate }}:</strong>
                        {{ app.email }} ·
                        <strong>{{ 'membershipReview.ownership' | translate }}:</strong>
                        {{ app.ownership_type }}
                      </p>
                      <p>
                        {{ app.address_house }} {{ app.address_post_office }}
                        {{ app.address_upazila }} {{ app.address_district }}
                        {{ app.address_division }}
                      </p>
                      <ol class="timeline">
                        @for (event of app.timeline; track $index) {
                          <li>
                            <strong>{{ 'membershipGov.events.' + event.event | translate }}</strong>
                            — {{ event.at | date: 'yyyy-MM-dd' }}
                            @if (event.actor) {
                              ({{ event.actor }})
                            }
                          </li>
                        }
                      </ol>
                      <div class="action-row">
                        @if (app.status === 'received') {
                          <button type="button" class="btn-secondary" (click)="startReview(app)">
                            {{ 'membershipReview.startReview' | translate }}
                          </button>
                        }
                        @if (app.status === 'under_review') {
                          <button type="button" class="btn-primary" (click)="approve(app)">
                            {{ 'membershipReview.approve' | translate }}
                          </button>
                        }
                        @if (app.status === 'received' || app.status === 'under_review') {
                          <button
                            type="button"
                            class="btn-danger"
                            (click)="rejectingId.set(app.id)"
                          >
                            {{ 'membershipReview.reject' | translate }}
                          </button>
                        }
                        <button type="button" class="btn-secondary" (click)="downloadLetter(app)">
                          {{ 'membershipReview.pdf' | translate }}
                        </button>
                      </div>
                      @if (rejectingId() === app.id) {
                        <div class="field">
                          <label for="reject-reason-{{ app.id }}">{{
                            'membershipReview.rejectReason' | translate
                          }}</label>
                          @if (consoleOn) {
                            <app-reason-picker
                              [category]="reasonCategory"
                              [inputId]="'reject-reason-' + app.id"
                              [value]="rejectReason"
                              (valueChange)="rejectReason = $event"
                            />
                          } @else {
                            <textarea
                              id="reject-reason-{{ app.id }}"
                              rows="2"
                              [(ngModel)]="rejectReason"
                            ></textarea>
                          }
                          <button type="button" class="btn-danger" (click)="reject(app)">
                            {{ 'membershipReview.confirmReject' | translate }}
                          </button>
                        </div>
                      }
                    </td>
                  </tr>
                }
              }
            </tbody>
          </table>
        </div>
      }
    </div>
  `,
  styles: [
    `
      .page-container {
        display: grid;
        gap: var(--space-md);
      }
      .page-header h1 {
        display: flex;
        align-items: center;
        gap: var(--space-sm);
      }
      .muted {
        color: var(--color-on-surface-variant);
      }
      .mr-filters {
        display: flex;
        flex-wrap: wrap;
        gap: var(--space-sm);
      }
      .mr-chip {
        min-height: var(--touch-target-dense);
        padding: 0 var(--space-md);
        border: 1px solid var(--color-outline);
        border-radius: var(--radius-full);
        background: var(--color-surface);
        color: var(--color-on-surface);
        font: var(--text-label-lg);
        cursor: pointer;
      }
      .mr-chip.active {
        background: var(--color-secondary-container);
        border-color: var(--color-secondary-container);
        color: var(--color-on-secondary-container);
      }
      .mr-chip:focus-visible {
        outline: 3px solid var(--color-primary);
        outline-offset: 2px;
      }
      .mr-num {
        font-variant-numeric: tabular-nums;
        font-family: var(--font-mono);
      }
      .detail-row td {
        background: var(--color-surface-container-low);
      }
      .action-row {
        display: flex;
        gap: var(--space-sm);
        flex-wrap: wrap;
        margin-top: var(--space-sm);
      }
      .action-row button {
        min-height: var(--touch-target-dense);
      }
      .timeline {
        margin-left: 1.1rem;
      }
      tr.overdue td {
        border-inline-start: 4px solid var(--color-error);
      }
    `,
  ],
})
export class MembershipReviewComponent implements OnInit {
  private readonly governance = inject(GovernanceService);
  private readonly admin = inject(AdminService);
  /** admin_console: search box and canned reject reasons. */
  readonly consoleOn = inject(FeatureFlagService).isEnabled('admin_console');
  readonly reasonCategory = REASON_CATEGORY.application;
  private searchTerm = '';

  readonly statusFilters = ['received', 'under_review', 'approved', 'rejected', 'all'] as const;
  readonly filter = signal<string>('all');
  readonly applications = signal<MembershipApplication[]>([]);
  readonly loading = signal(true);
  readonly openId = signal<number | null>(null);
  readonly rejectingId = signal<number | null>(null);
  rejectReason = '';

  ngOnInit(): void {
    this.load();
  }

  load(): void {
    this.loading.set(true);
    this.admin
      .listApplications(
        this.filter() === 'all' ? undefined : this.filter(),
        this.searchTerm || undefined,
      )
      .subscribe({
        next: (rows) => {
          this.applications.set(rows);
          this.loading.set(false);
        },
        error: () => this.loading.set(false),
      });
  }

  onSearch(term: string): void {
    this.searchTerm = term;
    this.load();
  }

  toggleDetail(id: number): void {
    this.openId.set(this.openId() === id ? null : id);
    this.rejectingId.set(null);
  }

  startReview(app: MembershipApplication): void {
    this.governance.startReview(app.id).subscribe({ next: () => this.load() });
  }

  approve(app: MembershipApplication): void {
    this.governance.approveApplication(app.id, 'general').subscribe({ next: () => this.load() });
  }

  reject(app: MembershipApplication): void {
    if (!this.rejectReason.trim()) return;
    this.governance.rejectApplication(app.id, this.rejectReason).subscribe({
      next: () => {
        this.rejectReason = '';
        this.rejectingId.set(null);
        this.load();
      },
    });
  }

  downloadLetter(app: MembershipApplication): void {
    this.governance
      .applicationLetter(app.id)
      .subscribe((blob) => saveBlob(blob, `${app.application_no}.pdf`));
  }

  statusTone(status: string): string {
    if (status === 'approved') return 'good';
    if (status === 'rejected') return 'bad';
    if (status === 'under_review') return 'warn';
    return 'neutral';
  }

  /** Maps the legacy tone to the stitch v3 status-pill tone (presentation only). */
  pillTone(status: string): PillTone {
    const tone = this.statusTone(status);
    if (tone === 'good') return 'success';
    if (tone === 'bad') return 'error';
    if (tone === 'warn') return 'warning';
    return 'neutral';
  }

  slaTone(sla: SlaInfo): string {
    if (sla.state === 'met') return 'good';
    if (sla.state === 'overdue') return 'bad';
    if (sla.state === 'due_soon') return 'warn';
    return 'neutral';
  }
}
