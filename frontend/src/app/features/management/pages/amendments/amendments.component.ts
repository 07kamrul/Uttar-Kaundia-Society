import { ChangeDetectionStrategy, Component, OnInit, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { TranslatePipe, TranslateService } from '@ngx-translate/core';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';
import { PageHeaderComponent } from '../../../../shared/page-header/page-header.component';
import {
  StatusPillComponent,
  type PillTone,
} from '../../../../shared/status-pill/status-pill.component';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { LanguageService } from '../../../../core/services/language.service';
import {
  AmendmentsService,
  type AmendmentProposal,
  type AmendmentStatus,
  type ConstitutionVersion,
} from '../../../../core/services/amendments.service';
import {
  ResolutionBookService,
  type MeetingListItem,
} from '../../../../core/services/resolution-book.service';
import { localizeDigits } from '../../../../core/services/resolution-book.service';

import { DialogDirective } from '../../../../shared/dialog/dialog.directive';

@Component({
  selector: 'app-amendments-admin',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    DialogDirective,
    FormsModule,
    TranslatePipe,
    IconComponent,
    SectionLoaderComponent,
    PageHeaderComponent,
    StatusPillComponent,
  ],
  templateUrl: './amendments.component.html',
  styleUrl: './amendments.component.scss',
})
export class AmendmentsComponent implements OnInit {
  readonly statusFilters: (AmendmentStatus | 'all')[] = [
    'all',
    'submitted',
    'scheduled',
    'adopted',
    'rejected',
    'withdrawn',
  ];
  readonly loading = signal(true);
  readonly versionsLoading = signal(true);
  readonly error = signal('');
  readonly actionError = signal('');
  readonly proposals = signal<AmendmentProposal[]>([]);
  readonly versions = signal<ConstitutionVersion[]>([]);
  readonly meetings = signal<MeetingListItem[]>([]);
  readonly statusFilter = signal<AmendmentStatus | 'all'>('all');
  readonly busyId = signal<number | null>(null);
  readonly expandedVersionId = signal<number | null>(null);

  meetingChoice: Record<number, number | null> = {};
  decisionId: number | null = null;
  votesFor = 0;
  votesAgainst = 0;
  votesAbstain = 0;
  rejectingId: number | null = null;
  rejectReason = '';
  createOpen = false;
  createFormTitle = '';
  createFormRationale = '';
  createFormText = '';
  createFormDissolution = false;
  seedText = '';
  seedError = '';

  private readonly amendments = inject(AmendmentsService);
  private readonly resolutionBook = inject(ResolutionBookService);
  private readonly language = inject(LanguageService);
  private readonly translate = inject(TranslateService);

  /** Presentation only: proposal status -> pill tone. */
  statusPillTone(status: AmendmentStatus): PillTone {
    const tones: Record<string, PillTone> = {
      submitted: 'info',
      scheduled: 'warning',
      adopted: 'success',
    };
    return tones[status] ?? 'neutral';
  }
  readonly lang = this.language.lang;

  ngOnInit(): void {
    this.load();
    this.loadVersions();
    this.resolutionBook.listMeetings({ limit: 50 }).subscribe({
      next: (page) => this.meetings.set(page.items),
      error: () => this.meetings.set([]),
    });
  }

  dissolutionNotice(): string {
    return this.translate.instant('amendments.dissolutionNotice');
  }

  digits(value: number | string): string {
    return localizeDigits(value, this.lang());
  }

  setStatusFilter(status: AmendmentStatus | 'all'): void {
    this.statusFilter.set(status);
    this.load();
  }

  load(): void {
    this.loading.set(true);
    const filter = this.statusFilter();
    this.amendments.adminProposals(filter === 'all' ? undefined : filter).subscribe({
      next: (proposals) => {
        this.proposals.set(proposals);
        this.loading.set(false);
      },
      error: () => {
        this.error.set('amendments.loadError');
        this.loading.set(false);
      },
    });
  }

  loadVersions(): void {
    this.versionsLoading.set(true);
    this.amendments.versions().subscribe({
      next: (versions) => {
        this.versions.set(versions);
        this.versionsLoading.set(false);
      },
      error: () => {
        this.versions.set([]);
        this.versionsLoading.set(false);
      },
    });
  }

  private fail(err: unknown, fallback: string): string {
    const detail = (err as { error?: { detail?: string } })?.error?.detail;
    return (typeof detail === 'string' && detail) || this.translate.instant(fallback);
  }

  attachMeeting(proposal: AmendmentProposal): void {
    const meetingId = this.meetingChoice[proposal.id];
    if (!meetingId) return;
    this.busyId.set(proposal.id);
    this.actionError.set('');
    this.amendments.attachMeeting(proposal.id, meetingId).subscribe({
      next: () => {
        this.busyId.set(null);
        this.load();
      },
      error: (err) => {
        this.busyId.set(null);
        this.error.set(this.fail(err, 'common.saveFailed'));
      },
    });
  }

  openDecisionForm(proposal: AmendmentProposal): void {
    this.decisionId = proposal.id;
    this.rejectingId = null;
    this.votesFor = 0;
    this.votesAgainst = 0;
    this.votesAbstain = 0;
    this.actionError.set('');
  }

  recordDecision(proposal: AmendmentProposal): void {
    this.busyId.set(proposal.id);
    this.actionError.set('');
    this.amendments
      .decide(proposal.id, this.votesFor || 0, this.votesAgainst || 0, this.votesAbstain || 0)
      .subscribe({
        next: () => {
          this.busyId.set(null);
          this.decisionId = null;
          this.load();
          this.loadVersions();
        },
        error: (err) => {
          this.busyId.set(null);
          this.actionError.set(this.fail(err, 'common.saveFailed'));
        },
      });
  }

  openRejectForm(proposal: AmendmentProposal): void {
    this.rejectingId = proposal.id;
    this.decisionId = null;
    this.rejectReason = '';
    this.actionError.set('');
  }

  confirmReject(proposal: AmendmentProposal): void {
    if (!this.rejectReason.trim()) {
      this.actionError.set(this.translate.instant('amendments.rejectReasonRequired'));
      return;
    }
    this.busyId.set(proposal.id);
    this.actionError.set('');
    this.amendments.reject(proposal.id, this.rejectReason.trim()).subscribe({
      next: () => {
        this.busyId.set(null);
        this.rejectingId = null;
        this.load();
      },
      error: (err) => {
        this.busyId.set(null);
        this.actionError.set(this.fail(err, 'common.saveFailed'));
      },
    });
  }

  openCreateForm(): void {
    this.createFormTitle = '';
    this.createFormRationale = '';
    this.createFormText = '';
    this.createFormDissolution = false;
    this.actionError.set('');
    this.createOpen = true;
  }

  submitCreate(): void {
    this.amendments
      .adminCreateProposal({
        title: this.createFormTitle.trim(),
        rationale: this.createFormRationale.trim(),
        proposedText: this.createFormText,
        isDissolution: this.createFormDissolution,
      })
      .subscribe({
        next: () => {
          this.createOpen = false;
          this.load();
        },
        error: (err) => this.actionError.set(this.fail(err, 'common.saveFailed')),
      });
  }

  seedVersion(): void {
    this.seedError = '';
    this.amendments.seedInitialVersion(this.seedText).subscribe({
      next: () => {
        this.seedText = '';
        this.loadVersions();
      },
      error: (err) => (this.seedError = this.fail(err, 'common.saveFailed')),
    });
  }

  downloadCertificate(proposal: AmendmentProposal): void {
    this.amendments.downloadCertificate(proposal.id).subscribe((blob) => {
      const url = URL.createObjectURL(blob);
      const anchor = document.createElement('a');
      anchor.href = url;
      anchor.download = `${proposal.proposalNo}-certificate.pdf`;
      document.body.appendChild(anchor);
      anchor.click();
      anchor.remove();
      setTimeout(() => URL.revokeObjectURL(url), 1000);
    });
  }
}
