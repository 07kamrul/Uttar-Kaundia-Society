import {
  ChangeDetectionStrategy,
  Component,
  computed,
  input,
  linkedSignal,
  output,
} from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';
import { DialogDirective } from '../../../../shared/dialog/dialog.directive';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { BnDatePipe, BnNumberPipe, TakaPipe } from '../../../../shared/pipes/bn-pipes';
import { ReasonPickerComponent } from '../../../../shared/reason-picker/reason-picker.component';
import { REASON_CATEGORY } from '../../../../shared/reason-picker/reject-reasons';
import { isImageProof, methodLabelKey, type VerificationRow } from './verification-row';

export const MIN_REASON_LENGTH = 3;
const ZOOM_STEP = 0.5;
const ZOOM_MIN = 1;
const ZOOM_MAX = 3;
const ROTATE_STEP = 90;
const FULL_TURN = 360;

/** Client-only "check against the statement" aid. Never sent to the server. */
export const CHECKLIST_ITEMS = ['amount', 'trx', 'date'] as const;
type ChecklistItem = (typeof CHECKLIST_ITEMS)[number];

/**
 * Right-side review drawer (full screen on phones) for one member payment:
 * proof viewer with zoom/rotate, key facts, a checklist aid, the paid items,
 * and accept / reject-with-reason actions. Presentational: the page owns the calls.
 */
@Component({
  selector: 'app-payment-review-drawer',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    DialogDirective,
    TranslatePipe,
    IconComponent,
    ReasonPickerComponent,
    TakaPipe,
    BnDatePipe,
    BnNumberPipe,
  ],
  templateUrl: './payment-review-drawer.component.html',
  styleUrl: './payment-review-drawer.component.scss',
})
export class PaymentReviewDrawerComponent {
  readonly row = input.required<VerificationRow>();
  readonly busy = input(false);
  /** admin_console: canned reason chips instead of a plain textarea. */
  readonly useReasonPicker = input(false);

  readonly approve = output<void>();
  readonly reject = output<string>();
  readonly closed = output<void>();

  readonly reasonCategory = REASON_CATEGORY.payment;
  readonly checklistItems = CHECKLIST_ITEMS;

  // Every piece of local state resets when a different payment is shown.
  protected readonly zoomMin = ZOOM_MIN;
  protected readonly zoomMax = ZOOM_MAX;
  readonly zoom = linkedSignal<VerificationRow, number>({ source: this.row, computation: () => 1 });
  readonly rotation = linkedSignal<VerificationRow, number>({
    source: this.row,
    computation: () => 0,
  });
  readonly checks = linkedSignal<VerificationRow, ReadonlySet<ChecklistItem>>({
    source: this.row,
    computation: () => new Set(),
  });
  readonly rejecting = linkedSignal<VerificationRow, boolean>({
    source: this.row,
    computation: () => false,
  });
  readonly reason = linkedSignal<VerificationRow, string>({
    source: this.row,
    computation: () => '',
  });

  readonly isImage = computed(() => isImageProof(this.row().proofUrl));
  readonly proofTransform = computed(() => `scale(${this.zoom()}) rotate(${this.rotation()}deg)`);
  readonly checkedCount = computed(() => this.checks().size);
  readonly canReject = computed(
    () => this.reason().trim().length >= MIN_REASON_LENGTH && !this.busy(),
  );
  readonly isPending = computed(() => this.row().status === 'pending');
  readonly methodKey = computed(() => methodLabelKey(this.row().method));

  zoomIn(): void {
    this.zoom.update((z) => Math.min(ZOOM_MAX, z + ZOOM_STEP));
  }

  zoomOut(): void {
    this.zoom.update((z) => Math.max(ZOOM_MIN, z - ZOOM_STEP));
  }

  rotate(): void {
    this.rotation.update((r) => (r + ROTATE_STEP) % FULL_TURN);
  }

  isChecked(item: ChecklistItem): boolean {
    return this.checks().has(item);
  }

  toggleCheck(item: ChecklistItem): void {
    const next = new Set(this.checks());
    if (!next.delete(item)) next.add(item);
    this.checks.set(next);
  }

  startReject(): void {
    this.rejecting.set(true);
  }

  cancelReject(): void {
    this.rejecting.set(false);
    this.reason.set('');
  }

  onReasonInput(event: Event): void {
    this.reason.set((event.target as HTMLTextAreaElement).value);
  }

  confirmReject(): void {
    if (!this.canReject()) return;
    this.reject.emit(this.reason().trim());
  }
}
