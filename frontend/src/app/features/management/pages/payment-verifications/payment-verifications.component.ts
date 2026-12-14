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
import { HttpErrorResponse } from '@angular/common/http';
import { TranslatePipe, TranslateService } from '@ngx-translate/core';
import { map, type Observable } from 'rxjs';
import { errorCodeOf } from '../../../../core/errors/user-error';
import {
  InstallmentPaymentService,
  type PaymentStatus,
} from '../../../../core/services/installment-payment.service';
import { OtherFeeVerificationService } from '../../../../core/services/other-fee-verification.service';
import {
  CostSharePaymentService,
  type BulkApproveResult,
  type BulkItem,
  type PendingVerificationCounts,
} from '../../../../core/services/cost-share-payment.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { LanguageService } from '../../../../core/services/language.service';
import { ConfirmModalComponent } from '../../../../shared/confirm-modal/confirm-modal.component';
import { EmptyStateComponent } from '../../../../shared/empty-state/empty-state.component';
import { formatBnNumber, formatTakaAmount } from '../../../../shared/pipes/bn-format';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';
import { BnDatePipe, BnNumberPipe, TakaPipe } from '../../../../shared/pipes/bn-pipes';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { MIN_REASON_LENGTH, PaymentReviewDrawerComponent } from './payment-review-drawer.component';
import {
  METHOD_FILTERS,
  fromInstallment,
  fromOtherFee,
  fromShare,
  isImageProof,
  matchesSearch,
  methodLabelKey,
  type MethodFilter,
  type VerificationKind,
  type VerificationRow,
} from './verification-row';

export type { VerificationKind, VerificationRow } from './verification-row';

const FILTERS: readonly PaymentStatus[] = ['pending', 'approved', 'rejected'];
const BASE_KINDS: readonly VerificationKind[] = ['installment', 'cost_share'];
const OTHER_FEE_KINDS: readonly VerificationKind[] = [...BASE_KINDS, 'other_fee'];

interface CopyStatus {
  key: string;
  ok: boolean;
}

/** Committee queue: verify member-reported installment, cost-share and other-fee payments. */
import { PageHeaderComponent } from '../../../../shared/page-header/page-header.component';
@Component({
  selector: 'app-payment-verifications',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    PageHeaderComponent,
    TranslatePipe,
    BnNumberPipe,
    BnDatePipe,
    TakaPipe,
    IconComponent,
    SectionLoaderComponent,
    EmptyStateComponent,
    ConfirmModalComponent,
    PaymentReviewDrawerComponent,
  ],
  templateUrl: './payment-verifications.component.html',
  styleUrl: './payment-verifications.component.scss',
})
export class PaymentVerificationsComponent implements OnInit {
  private readonly service = inject(InstallmentPaymentService);
  private readonly shareService = inject(CostSharePaymentService);
  private readonly otherFeeService = inject(OtherFeeVerificationService);
  private readonly translate = inject(TranslateService);
  private readonly flags = inject(FeatureFlagService);
  private readonly language = inject(LanguageService);
  private readonly destroyRef = inject(DestroyRef);

  /** admin_console: canned reject reasons. */
  readonly consoleOn = computed(() => this.flags.isEnabled('admin_console'));
  /** admin_bulk_verify: tick several pending payments and approve them together. */
  readonly bulkOn = computed(() => this.flags.isEnabled('admin_bulk_verify'));
  readonly selection = signal<ReadonlyMap<string, BulkItem & { amount: number }>>(new Map());
  readonly selectedCount = computed(() => this.selection().size);
  readonly selectedTotal = computed(() =>
    [...this.selection().values()].reduce((sum, i) => sum + i.amount, 0),
  );
  readonly confirmingBulk = signal(false);
  readonly bulkBusy = signal(false);
  readonly bulkMessage = signal<{ kind: 'result' | 'stale' | 'error'; text: string } | null>(null);

  readonly filters = FILTERS;
  readonly methodFilters = METHOD_FILTERS;
  /** pay_verify_other_fees: a third tab for other-fee and picnic payments. */
  readonly otherFeesOn = computed(() => this.flags.isEnabled('pay_verify_other_fees'));
  readonly kinds = computed(() => (this.otherFeesOn() ? OTHER_FEE_KINDS : BASE_KINDS));
  readonly kind = signal<VerificationKind>('installment');
  readonly counts = signal<PendingVerificationCounts | null>(null);
  readonly filter = signal<PaymentStatus>('pending');
  readonly payments = signal<VerificationRow[]>([]);
  readonly loading = signal(true);
  readonly error = signal('');
  readonly busyKey = signal<string | null>(null);

  /** Client-side filters over the loaded queue (the list endpoints have no search). */
  readonly search = signal('');
  readonly method = signal<MethodFilter | null>(null);
  readonly visibleRows = computed(() => {
    const term = this.search();
    const method = this.method();
    return this.payments().filter(
      (r) => matchesSearch(r, term) && (!method || r.method.trim().toLowerCase() === method),
    );
  });
  readonly hasFilters = computed(() => this.search().trim() !== '' || this.method() !== null);
  readonly showCheckboxes = computed(() => this.bulkOn() && this.filter() === 'pending');

  /** The payment open in the review drawer. */
  readonly reviewing = signal<VerificationRow | null>(null);
  readonly copyStatus = signal<CopyStatus | null>(null);

  ngOnInit(): void {
    this.load();
    this.loadCounts();
  }

  countOf(kind: VerificationKind): number | null {
    const counts = this.counts();
    if (!counts) return null;
    if (kind === 'other_fee') return counts.otherFee;
    return kind === 'installment' ? counts.installment : counts.costShare;
  }

  methodKey(method: string): string | null {
    return methodLabelKey(method);
  }

  hasImageProof(p: VerificationRow): boolean {
    return isImageProof(p.proofUrl);
  }

  onSearch(event: Event): void {
    this.search.set((event.target as HTMLInputElement).value);
  }

  setMethod(method: MethodFilter | null): void {
    this.method.set(method);
  }

  clearFilters(): void {
    this.search.set('');
    this.method.set(null);
  }

  // ---- bulk approve (admin_bulk_verify) ----

  /** Unique per row; other fees carry their table (`other_fee:picnic:4`) since fee and picnic ids overlap. */
  private keyOf(p: Pick<VerificationRow, 'kind' | 'id' | 'feeKind'>): string {
    return p.kind === 'other_fee' && p.feeKind
      ? `other_fee:${p.feeKind}:${p.id}`
      : `${p.kind}:${p.id}`;
  }

  private keyOfItem(i: BulkItem): string {
    return i.kind === 'other_fee' && i.id_ref ? `other_fee:${i.id_ref}` : `${i.kind}:${i.id}`;
  }

  private bulkItemOf(p: VerificationRow): BulkItem & { amount: number } {
    const item: BulkItem =
      p.kind === 'other_fee' && p.feeKind
        ? OtherFeeVerificationService.bulkItem(p.feeKind, p.id)
        : { kind: p.kind, id: p.id };
    return { ...item, amount: p.amount };
  }

  rowKey(p: VerificationRow): string {
    return this.keyOf(p);
  }

  testId(prefix: string, p: VerificationRow): string {
    return `${prefix}-${this.keyOf(p).replaceAll(':', '-')}`;
  }

  isSelected(p: VerificationRow): boolean {
    return this.selection().has(this.keyOf(p));
  }

  toggle(p: VerificationRow): void {
    const next = new Map(this.selection());
    if (!next.delete(this.keyOf(p))) next.set(this.keyOf(p), this.bulkItemOf(p));
    this.selection.set(next);
  }

  private selectableRows(): VerificationRow[] {
    return this.visibleRows().filter((r) => r.status === 'pending');
  }

  allSelected(): boolean {
    const rows = this.selectableRows();
    return rows.length > 0 && rows.every((r) => this.isSelected(r));
  }

  toggleAll(): void {
    const next = new Map(this.selection());
    const all = this.allSelected();
    for (const r of this.selectableRows()) {
      if (all) next.delete(this.keyOf(r));
      else next.set(this.keyOf(r), this.bulkItemOf(r));
    }
    this.selection.set(next);
  }

  clearSelection(): void {
    this.selection.set(new Map());
  }

  private bulkFigures(): { count: string; total: string } {
    const lang = this.language.lang();
    return {
      count: formatBnNumber(this.selectedCount(), lang),
      total: formatTakaAmount(this.selectedTotal(), lang),
    };
  }

  bulkBarText(): string {
    return this.translate.instant('adminConsole.bulk.selected', this.bulkFigures());
  }

  bulkConfirmText(): string {
    return this.translate.instant('adminConsole.bulk.confirmMessage', this.bulkFigures());
  }

  askBulk(): void {
    if (this.selectedCount() > 0) this.confirmingBulk.set(true);
  }

  runBulk(): void {
    const items: BulkItem[] = [...this.selection().values()].map(
      ({ amount: _amount, ...item }) => item,
    );
    if (items.length === 0 || this.bulkBusy()) return;
    this.bulkBusy.set(true);
    this.bulkMessage.set(null);
    this.shareService
      .bulkApprove(items, items.length, this.selectedTotal().toFixed(2))
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (result) => this.onBulkDone(result),
        error: (err: unknown) => this.onBulkError(err),
      });
  }

  private onBulkDone(result: BulkApproveResult): void {
    this.bulkBusy.set(false);
    this.confirmingBulk.set(false);
    const approved = new Set(result.approved.map((a) => this.keyOfItem(a)));
    const failedKeys = new Set(result.failed.map((f) => this.keyOfItem(f)));
    // Failed rows stay selected so the admin can see them and try again.
    this.selection.set(new Map([...this.selection()].filter(([key]) => failedKeys.has(key))));
    this.payments.update((rows) => rows.filter((r) => !approved.has(this.keyOf(r))));
    this.loadCounts();
    const lang = this.language.lang();
    const reasons = [
      ...new Set(
        result.failed.map((f) => this.translate.instant(`adminConsole.bulk.fail.${f.code}`)),
      ),
    ].join(', ');
    const text =
      result.failed.length === 0
        ? this.translate.instant('adminConsole.bulk.resultAll', {
            ok: formatBnNumber(result.approvedCount, lang),
          })
        : this.translate.instant('adminConsole.bulk.result', {
            ok: formatBnNumber(result.approvedCount, lang),
            failed: formatBnNumber(result.failed.length, lang),
            reasons,
          });
    this.bulkMessage.set({ kind: 'result', text });
  }

  private onBulkError(err: unknown): void {
    this.bulkBusy.set(false);
    this.confirmingBulk.set(false);
    const stale =
      errorCodeOf(err) === 'BULK_SELECTION_STALE' ||
      (err instanceof HttpErrorResponse && err.status === 409);
    if (stale) {
      this.selection.set(new Map());
      this.bulkMessage.set({
        kind: 'stale',
        text: this.translate.instant('adminConsole.bulk.stale'),
      });
      this.load();
      this.loadCounts();
      return;
    }
    this.bulkMessage.set({
      kind: 'error',
      text: this.translate.instant('adminConsole.bulk.error'),
    });
  }

  setKind(kind: VerificationKind): void {
    if (kind === this.kind()) return;
    this.kind.set(kind);
    this.payments.set([]);
    this.load();
  }

  setFilter(status: PaymentStatus): void {
    if (status === this.filter() && this.loading()) return;
    this.filter.set(status);
    this.payments.set([]);
    this.load();
  }

  load(): void {
    this.loading.set(true);
    this.error.set('');
    const requested = this.filter();
    const requestedKind = this.kind();
    this.sourceFor(requestedKind, requested)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (rows) => {
          if (this.filter() !== requested || this.kind() !== requestedKind) return;
          this.payments.set(rows);
          this.loading.set(false);
        },
        error: () => {
          if (this.filter() !== requested || this.kind() !== requestedKind) return;
          this.error.set(this.translate.instant('admin.paymentVerifications.loadError'));
          this.loading.set(false);
        },
      });
  }

  private sourceFor(kind: VerificationKind, status: PaymentStatus): Observable<VerificationRow[]> {
    const t = (key: string): string => this.translate.instant(key);
    if (kind === 'installment') {
      return this.service
        .listForAdmin(status)
        .pipe(map((rows) => rows.map((r) => fromInstallment(r, t))));
    }
    if (kind === 'other_fee') {
      return this.otherFeeService
        .listForAdmin(status)
        .pipe(map((rows) => rows.map((r) => fromOtherFee(r))));
    }
    return this.shareService
      .listForAdmin(status)
      .pipe(map((rows) => rows.map((r) => fromShare(r, t))));
  }

  private loadCounts(): void {
    this.shareService
      .pendingCounts()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (counts) => this.counts.set(counts),
        error: () => this.counts.set(null),
      });
  }

  // ---- copy TrxID ----

  copyRef(p: VerificationRow): void {
    const key = this.keyOf(p);
    const clipboard = typeof navigator !== 'undefined' ? navigator.clipboard : undefined;
    if (!clipboard?.writeText || !p.transactionRef) {
      this.copyStatus.set({ key, ok: false });
      return;
    }
    clipboard.writeText(p.transactionRef).then(
      () => this.copyStatus.set({ key, ok: true }),
      () => this.copyStatus.set({ key, ok: false }),
    );
  }

  // ---- review drawer ----

  review(p: VerificationRow): void {
    this.reviewing.set(p);
  }

  closeReview(): void {
    this.reviewing.set(null);
  }

  isBusy(p: VerificationRow): boolean {
    return this.busyKey() === this.keyOf(p);
  }

  approve(payment: VerificationRow): void {
    this.error.set('');
    this.busyKey.set(this.keyOf(payment));
    this.approveCall(payment)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: () => this.afterReview(payment),
        error: (err: HttpErrorResponse) => this.onActionError(err),
      });
  }

  /** Every rejection needs its own reason (audit rule); the drawer enforces it too. */
  reject(payment: VerificationRow, reason: string): void {
    const text = reason.trim();
    if (text.length < MIN_REASON_LENGTH || this.busyKey() !== null) return;
    this.error.set('');
    this.busyKey.set(this.keyOf(payment));
    this.rejectCall(payment, text)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: () => this.afterReview(payment),
        error: (err: HttpErrorResponse) => this.onActionError(err),
      });
  }

  private approveCall(p: VerificationRow): Observable<unknown> {
    if (p.kind === 'other_fee' && p.feeKind) return this.otherFeeService.approve(p.feeKind, p.id);
    return p.kind === 'installment' ? this.service.approve(p.id) : this.shareService.approve(p.id);
  }

  private rejectCall(p: VerificationRow, reason: string): Observable<unknown> {
    if (p.kind === 'other_fee' && p.feeKind) {
      return this.otherFeeService.reject(p.feeKind, p.id, reason);
    }
    return p.kind === 'installment'
      ? this.service.reject(p.id, reason)
      : this.shareService.reject(p.id, reason);
  }

  private afterReview(done: VerificationRow): void {
    this.busyKey.set(null);
    this.loadCounts();
    const doneKey = this.keyOf(done);
    this.payments.update((rows) => rows.filter((p) => this.keyOf(p) !== doneKey));
    const nextSelection = new Map(this.selection());
    if (nextSelection.delete(doneKey)) this.selection.set(nextSelection);
    const open = this.reviewing();
    if (open && this.keyOf(open) === doneKey) this.closeReview();
  }

  private onActionError(err: HttpErrorResponse): void {
    this.busyKey.set(null);
    this.closeReview();
    const detail = typeof err.error?.detail === 'string' ? err.error.detail : '';
    this.error.set(detail || this.translate.instant('admin.paymentVerifications.actionError'));
    this.load();
  }
}
