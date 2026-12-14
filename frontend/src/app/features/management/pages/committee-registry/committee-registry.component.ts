import {
  ChangeDetectionStrategy,
  Component,
  OnInit,
  computed,
  effect,
  inject,
  signal,
} from '@angular/core';
import { FormsModule } from '@angular/forms';
import { TranslatePipe, TranslateService } from '@ngx-translate/core';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { DatePickerComponent } from '../../../../shared/date-picker/date-picker.component';
import {
  MemberPickerComponent,
  type MemberPickerOption,
} from '../../../../shared/member-picker/member-picker.component';
import { ConfirmModalComponent } from '../../../../shared/confirm-modal/confirm-modal.component';
import { DialogDirective } from '../../../../shared/dialog/dialog.directive';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import { LanguageService } from '../../../../core/services/language.service';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';
import { PageHeaderComponent } from '../../../../shared/page-header/page-header.component';
import { StatTileComponent } from '../../../../shared/stat-tile/stat-tile.component';
import { CommitteeBoardComponent } from './committee-board/committee-board.component';
import {
  CommitteeRegistryService,
  type PostHistory,
  type PostVacancy,
  type RegistryPost,
  type SlaInfo,
} from '../../../../core/services/committee-registry.service';
import { localizeDigits } from '../../../../core/services/resolution-book.service';

type Tone = 'good' | 'bad' | 'warn' | 'neutral';

interface TermFormState {
  editingTermId: number | null;
  postKey: string;
  memberId: number[];
  termStart: string;
  termEnd: string;
  isCaretaker: boolean;
  notes: string;
}

@Component({
  selector: 'app-committee-registry',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    TranslatePipe,
    FormsModule,
    IconComponent,
    DatePickerComponent,
    MemberPickerComponent,
    ConfirmModalComponent,
    DialogDirective,
    SectionLoaderComponent,
    CommitteeBoardComponent,
    PageHeaderComponent,
    StatTileComponent,
  ],
  templateUrl: './committee-registry.component.html',
  styleUrl: './committee-registry.component.scss',
})
export class CommitteeRegistryComponent implements OnInit {
  private readonly registry = inject(CommitteeRegistryService);
  private readonly adminService = inject(AdminService);
  private readonly auth = inject(AuthService);
  private readonly language = inject(LanguageService);
  private readonly translate = inject(TranslateService);

  readonly lang = this.language.lang;
  /** True only for accounts holding committee_registry.manage; the board is
   * readable by every authenticated account, admin actions are not. */
  readonly canManage = computed(() => this.auth.hasPermission('committee_registry.manage'));
  readonly loading = signal(true);
  readonly saving = signal(false);
  readonly error = signal('');
  readonly posts = signal<RegistryPost[]>([]);
  readonly view = signal<'board' | 'table'>('board');
  readonly vacancies = signal<PostVacancy[]>([]);
  readonly members = signal<MemberPickerOption[]>([]);

  readonly termForm = signal<TermFormState | null>(null);
  /** Lock page scrolling while the term-form popup is open. */
  readonly lockPageScrollForTermForm = effect(() => {
    document.body.style.overflow = this.termForm() ? 'hidden' : '';
  });
  readonly histories = signal<Record<string, PostHistory | undefined>>({});
  readonly removalVacancyId = signal<number | null>(null);
  readonly decisionVacancyId = signal<number | null>(null);

  readonly resignPost = signal<RegistryPost | null>(null);
  readonly decideTarget = signal<{ vacancy: PostVacancy; decision: 'removed' | 'retained' } | null>(
    null,
  );

  readonly caseFilter = signal<'all' | 'pending' | 'progress' | 'decided'>('all');

  // Plain form state: template-driven ngModel mutates these directly and the
  // DOM event marks the OnPush component dirty (same pattern as the
  // membership-governance page).
  investigationNote = '';
  decisionNote = '';

  readonly anyExpired = computed(() => this.posts().some((post) => post.status === 'expired'));

  readonly counts = computed(() => {
    const counts = { pending: 0, progress: 0, decided: 0 };
    for (const vacancy of this.vacancies()) {
      if (vacancy.status === 'pending_acknowledgement') counts.pending += 1;
      else if (vacancy.status === 'decided') counts.decided += 1;
      else counts.progress += 1;
    }
    return counts;
  });

  readonly filteredVacancies = computed(() => {
    const filter = this.caseFilter();
    if (filter === 'all') return this.vacancies();
    return this.vacancies().filter((vacancy) => {
      if (filter === 'pending') return vacancy.status === 'pending_acknowledgement';
      if (filter === 'decided') return vacancy.status === 'decided';
      return vacancy.status === 'investigation' || vacancy.status === 'acknowledged';
    });
  });

  ngOnInit(): void {
    this.load();
    if (this.canManage()) {
      this.adminService.listMembers().subscribe({
        next: (members) =>
          this.members.set(
            members
              .filter((member) => member.status === 'approved')
              .map((member) => ({
                id: Number(member.id),
                fullName: member.fullName,
                memberId: member.memberId,
              })),
          ),
        error: () => this.members.set([]),
      });
    }
  }

  load(): void {
    this.loading.set(true);
    this.registry.overview().subscribe({
      next: (overview) => {
        this.posts.set(overview.posts);
        this.loading.set(false);
      },
      error: () => {
        this.error.set('committeeRegistry.loadError');
        this.loading.set(false);
      },
    });
    if (this.canManage()) {
      this.loadVacancies();
    }
  }

  loadVacancies(): void {
    this.registry.vacancies().subscribe({
      next: (page) => this.vacancies.set(page.items),
      error: () => this.vacancies.set([]),
    });
  }

  memberOptions(): MemberPickerOption[] {
    return this.members();
  }

  postLabel(post: RegistryPost): string {
    return this.lang() === 'bn' ? post.bn : post.en;
  }

  postNameByKey(postKey: string): string {
    const post = this.posts().find((candidate) => candidate.key === postKey);
    return post ? this.postLabel(post) : postKey;
  }

  hasOpenVacancyFor(postKey: string): boolean {
    return this.vacancies().some(
      (vacancy) =>
        vacancy.postKey === postKey &&
        (vacancy.status === 'pending_acknowledgement' || vacancy.status === 'investigation'),
    );
  }

  /** data-tone for the vacancy status tag; '' falls back to the blue class in the template. */
  vacancyStatusTone(vacancy: PostVacancy): 'good' | 'warn' | 'bad' | '' {
    if (vacancy.status === 'decided') return 'good';
    if (vacancy.status === 'pending_acknowledgement') return 'warn';
    if (vacancy.status === 'investigation') return 'bad';
    return '';
  }

  /** data-tone for the SLA badge; '' falls back to the blue class in the template. */
  slaTone(sla: SlaInfo): 'good' | 'warn' | 'bad' | '' {
    if (sla.state === 'met') return 'good';
    if (sla.state === 'due_soon') return 'warn';
    if (sla.state === 'overdue') return 'bad';
    return '';
  }

  /** Whole days until the member response deadline; negative once overdue. */
  slaDays(vacancy: PostVacancy): number | null {
    if (!vacancy.responseDeadline || vacancy.status === 'decided') return null;
    const deadline = new Date(
      `${vacancy.responseDeadline.length === 10 ? vacancy.responseDeadline + 'T00:00:00' : vacancy.responseDeadline}`,
    );
    if (Number.isNaN(deadline.getTime())) return null;
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    return Math.round((deadline.getTime() - today.getTime()) / 86_400_000);
  }

  slaAbsDays(vacancy: PostVacancy): number {
    return Math.abs(this.slaDays(vacancy) ?? 0);
  }

  initials(name: string): string {
    return name
      .split(/\s+/)
      .filter(Boolean)
      .slice(0, 2)
      .map((part) => part[0])
      .join('')
      .toUpperCase();
  }

  memberName(vacancy: PostVacancy): string {
    return vacancy.member?.fullName ?? String(vacancy.memberId ?? '');
  }

  /** Filed → Under review → Decided rail for the case card. */
  caseSteps(vacancy: PostVacancy): { labelKey: string; done: boolean; current: boolean }[] {
    const filed = true;
    const review = vacancy.status === 'acknowledged' || vacancy.status === 'investigation';
    const decided = vacancy.status === 'decided';
    return [
      {
        labelKey: 'committeeRegistry.steps.filed',
        done: filed && (review || decided),
        current: filed && !review && !decided,
      },
      {
        labelKey: 'committeeRegistry.steps.review',
        done: review && decided,
        current: review && !decided,
      },
      { labelKey: 'committeeRegistry.steps.decided', done: decided, current: decided },
    ];
  }

  historyFor(postKey: string): PostHistory | undefined {
    return this.histories()[postKey];
  }

  toggleHistory(postKey: string): void {
    if (this.histories()[postKey]) {
      const next = { ...this.histories() };
      delete next[postKey];
      this.histories.set(next);
      return;
    }
    this.registry.postHistory(postKey).subscribe({
      next: (history) => this.histories.set({ ...this.histories(), [postKey]: history }),
      error: () => this.error.set('committeeRegistry.loadError'),
    });
  }

  removalFor(vacancyId: number): number | null {
    return this.removalVacancyId() === vacancyId ? vacancyId : null;
  }

  decisionFor(vacancyId: number): number | null {
    return this.decisionVacancyId() === vacancyId ? vacancyId : null;
  }

  toggleDecision(vacancyId: number): void {
    this.decisionNote = '';
    this.decisionVacancyId.set(this.decisionVacancyId() === vacancyId ? null : vacancyId);
  }

  // ----- term form -----

  startEditTerm(post: RegistryPost): void {
    this.termForm.set({
      editingTermId: post.term?.id ?? null,
      postKey: post.key,
      memberId: post.term?.memberId ? [post.term.memberId] : [],
      termStart: post.term?.termStart ?? '',
      termEnd: post.term?.termEnd ?? '',
      isCaretaker: post.term?.isCaretaker ?? false,
      notes: post.term?.notes ?? '',
    });
  }

  /** Board "fill vacant seat" entry point: a fresh term form, post preselected
   * and term start defaulting to today. */
  assignToPost(postKey: string): void {
    this.termForm.set({
      editingTermId: null,
      postKey,
      memberId: [],
      termStart: new Date().toISOString().slice(0, 10),
      termEnd: '',
      isCaretaker: false,
      notes: '',
    });
  }

  closeTermForm(): void {
    this.termForm.set(null);
  }

  /** Close the term popup on a true backdrop click; taps inside the card
   * bubble here too, so require the backdrop itself as the target. */
  onTermBackdropClick(event: MouseEvent): void {
    if (event.target === event.currentTarget) this.closeTermForm();
  }

  saveTerm(): void {
    const form = this.termForm();
    if (!form || !form.memberId.length || !form.termStart || this.saving()) return;
    this.saving.set(true);
    this.error.set('');
    const memberId = form.memberId[0];
    if (form.editingTermId !== null) {
      this.registry
        .updateTerm(form.editingTermId, {
          termStart: form.termStart,
          termEnd: form.termEnd || null,
          isCaretaker: form.isCaretaker,
          notes: form.notes || null,
        })
        .subscribe({ next: () => this.afterSave(), error: (err) => this.fail(err) });
    } else {
      this.registry
        .createTerm({
          postKey: form.postKey,
          memberId,
          termStart: form.termStart,
          termEnd: form.termEnd || null,
          isCaretaker: form.isCaretaker,
          notes: form.notes || null,
        })
        .subscribe({ next: () => this.afterSave(), error: (err) => this.fail(err) });
    }
  }

  private afterSave(): void {
    this.saving.set(false);
    this.termForm.set(null);
    this.histories.set({});
    this.load();
  }

  // ----- resignation / removal -----

  askResign(post: RegistryPost): void {
    this.resignPost.set(post);
  }

  confirmResign(): void {
    const post = this.resignPost();
    if (!post?.holder) return;
    this.saving.set(true);
    this.registry.submitResignation(post.key, '', post.holder.id).subscribe({
      next: () => {
        this.saving.set(false);
        this.resignPost.set(null);
        this.loadVacancies();
        this.load();
      },
      error: (err) => this.fail(err),
    });
  }

  startRemoval(vacancy: PostVacancy): void {
    this.removalVacancyId.set(vacancy.id);
    this.investigationNote = '';
  }

  issueRemoval(vacancy: PostVacancy): void {
    const note = this.investigationNote.trim();
    if (!note) return;
    this.saving.set(true);
    this.registry.issueRemovalNotice(vacancy.id, note).subscribe({
      next: () => {
        this.saving.set(false);
        this.removalVacancyId.set(null);
        this.investigationNote = '';
        this.loadVacancies();
      },
      error: (err) => this.fail(err),
    });
  }

  acknowledge(vacancy: PostVacancy): void {
    this.saving.set(true);
    this.registry.acknowledgeVacancy(vacancy.id).subscribe({
      next: () => {
        this.saving.set(false);
        this.loadVacancies();
      },
      error: (err) => this.fail(err),
    });
  }

  askDecide(vacancy: PostVacancy, decision: 'removed' | 'retained'): void {
    this.decideTarget.set({ vacancy, decision });
    this.decisionNote = '';
  }

  decideMessage(): string {
    const target = this.decideTarget();
    if (!target) return '';
    const key =
      target.decision === 'removed'
        ? 'committeeRegistry.decideRemovedConfirm'
        : 'committeeRegistry.decideRetainedConfirm';
    return this.translate.instant(key, {
      member: target.vacancy.member?.fullName ?? String(target.vacancy.memberId ?? ''),
    });
  }

  confirmDecide(): void {
    const target = this.decideTarget();
    if (!target || !this.decisionNote.trim()) return;
    this.saving.set(true);
    this.registry.decideVacancy(target.vacancy.id, target.decision, this.decisionNote).subscribe({
      next: () => {
        this.saving.set(false);
        this.decideTarget.set(null);
        this.loadVacancies();
        this.load();
      },
      error: (err) => this.fail(err),
    });
  }

  // ----- helpers -----

  private fail(err: { error?: { detail?: string } }): void {
    this.saving.set(false);
    this.error.set(err.error?.detail || 'committeeRegistry.actionError');
  }

  fmtDate(iso: string | null): string {
    if (!iso) return '—';
    const date = new Date(iso.length === 10 ? `${iso}T00:00:00` : iso);
    if (Number.isNaN(date.getTime())) return iso;
    return date.toLocaleDateString(this.lang() === 'bn' ? 'bn-BD' : 'en-GB', {
      day: 'numeric',
      month: 'short',
      year: 'numeric',
    });
  }

  digits(value: number | string): string {
    return localizeDigits(value, this.lang());
  }
}
