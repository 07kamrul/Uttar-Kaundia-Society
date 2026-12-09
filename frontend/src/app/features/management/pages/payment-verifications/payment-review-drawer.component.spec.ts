import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { PaymentReviewDrawerComponent } from './payment-review-drawer.component';
import type { VerificationRow } from './verification-row';

function makeRow(overrides: Partial<VerificationRow> = {}): VerificationRow {
  return {
    kind: 'installment',
    id: 1,
    memberName: 'Rahim',
    memberDisplayId: 'M-001',
    headline: 'January 2026',
    items: [{ label: 'January 2026', amount: 500 }],
    amount: 500,
    remaining: null,
    method: 'bkash',
    transactionRef: 'TRX123',
    accountSnapshot: null,
    paidOn: '2026-01-05',
    submittedAt: null,
    senderAccount: null,
    note: null,
    rejectionReason: null,
    proofUrl: '/uploads/proof.png',
    status: 'pending',
    ...overrides,
  };
}

describe('PaymentReviewDrawerComponent', () => {
  let fixture: ComponentFixture<PaymentReviewDrawerComponent>;
  let el: HTMLElement;

  const q = <T extends HTMLElement = HTMLElement>(testId: string): T | null =>
    el.querySelector<T>(`[data-testid="${testId}"]`);
  const click = (testId: string): void => {
    q(testId)!.click();
    fixture.detectChanges();
  };
  const setup = (row: VerificationRow = makeRow(), busy = false): void => {
    fixture.componentRef.setInput('row', row);
    fixture.componentRef.setInput('busy', busy);
    fixture.detectChanges();
  };
  const typeReason = (value: string): void => {
    const ta = el.querySelector<HTMLTextAreaElement>('textarea')!;
    ta.value = value;
    ta.dispatchEvent(new Event('input'));
    fixture.detectChanges();
  };

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [PaymentReviewDrawerComponent],
      providers: [provideTranslateService()],
    }).compileComponents();
    fixture = TestBed.createComponent(PaymentReviewDrawerComponent);
    el = fixture.nativeElement as HTMLElement;
  });

  it('emits approve when the approve button is clicked', () => {
    setup();
    const spy = vi.fn();
    fixture.componentInstance.approve.subscribe(spy);
    click('approve');
    expect(spy).toHaveBeenCalledTimes(1);
  });

  it('shows the reject form only after startReject and hides it on cancel', () => {
    setup();
    expect(q('pv-reject-form')).toBeNull();
    click('reject');
    expect(q('pv-reject-form')).not.toBeNull();
    expect(q('approve')).toBeNull();

    fixture.componentInstance.cancelReject();
    fixture.detectChanges();
    expect(q('pv-reject-form')).toBeNull();
    expect(q('approve')).not.toBeNull();
  });

  it('cancelReject clears the typed reason', () => {
    setup();
    click('reject');
    typeReason('bad proof');
    fixture.componentInstance.cancelReject();
    expect(fixture.componentInstance.reason()).toBe('');
  });

  it('disables confirm until the reason has at least 3 non-space characters', () => {
    setup();
    click('reject');
    expect(q<HTMLButtonElement>('confirm-reject')!.disabled).toBe(true);
    typeReason('  ab  ');
    expect(q<HTMLButtonElement>('confirm-reject')!.disabled).toBe(true);
    typeReason('abc');
    expect(q<HTMLButtonElement>('confirm-reject')!.disabled).toBe(false);
  });

  it('emits the trimmed reason on confirm', () => {
    setup();
    const spy = vi.fn();
    fixture.componentInstance.reject.subscribe(spy);
    click('reject');
    typeReason('  wrong amount  ');
    click('confirm-reject');
    expect(spy).toHaveBeenCalledWith('wrong amount');
  });

  it('does not emit reject when the reason is too short', () => {
    setup();
    const spy = vi.fn();
    fixture.componentInstance.reject.subscribe(spy);
    click('reject');
    typeReason('no');
    fixture.componentInstance.confirmReject();
    expect(spy).not.toHaveBeenCalled();
  });

  it('does not emit reject while busy even with a valid reason', () => {
    setup();
    const spy = vi.fn();
    fixture.componentInstance.reject.subscribe(spy);
    click('reject');
    typeReason('valid reason');
    fixture.componentRef.setInput('busy', true);
    fixture.detectChanges();
    expect(q<HTMLButtonElement>('confirm-reject')!.disabled).toBe(true);
    fixture.componentInstance.confirmReject();
    expect(spy).not.toHaveBeenCalled();
  });

  it('disables approve and reject buttons while busy', () => {
    setup(makeRow(), true);
    expect(q<HTMLButtonElement>('approve')!.disabled).toBe(true);
    expect(q<HTMLButtonElement>('reject')!.disabled).toBe(true);
  });

  it('zooms in up to the max of 3 and disables zoom-in there', () => {
    setup();
    const c = fixture.componentInstance;
    for (let i = 0; i < 10; i++) c.zoomIn();
    fixture.detectChanges();
    expect(c.zoom()).toBe(3);
    expect(q<HTMLButtonElement>('proof-zoom-in')!.disabled).toBe(true);
    expect(q('proof-image')!.style.transform).toContain('scale(3)');
  });

  it('zooms out down to the min of 1 and disables zoom-out there', () => {
    setup();
    const c = fixture.componentInstance;
    expect(q<HTMLButtonElement>('proof-zoom-out')!.disabled).toBe(true);
    click('proof-zoom-in');
    expect(c.zoom()).toBe(1.5);
    expect(q<HTMLButtonElement>('proof-zoom-out')!.disabled).toBe(false);
    c.zoomOut();
    c.zoomOut();
    expect(c.zoom()).toBe(1);
  });

  it('rotates in 90 degree steps and wraps at 360', () => {
    setup();
    const c = fixture.componentInstance;
    click('proof-rotate');
    expect(c.rotation()).toBe(90);
    expect(q('proof-image')!.style.transform).toContain('rotate(90deg)');
    c.rotate();
    c.rotate();
    c.rotate();
    expect(c.rotation()).toBe(0);
  });

  it('resets zoom, rotation and reject state when a different row is shown', () => {
    setup();
    const c = fixture.componentInstance;
    c.zoomIn();
    c.rotate();
    c.startReject();
    fixture.componentRef.setInput('row', makeRow({ id: 2 }));
    fixture.detectChanges();
    expect(c.zoom()).toBe(1);
    expect(c.rotation()).toBe(0);
    expect(c.rejecting()).toBe(false);
  });

  it('hides zoom tools for non-image proofs', () => {
    setup(makeRow({ proofUrl: '/uploads/proof.pdf' }));
    expect(q('proof-image')).toBeNull();
    expect(q('proof-zoom-in')).toBeNull();
  });

  it('emits closed from the close button and the scrim', () => {
    setup();
    const spy = vi.fn();
    fixture.componentInstance.closed.subscribe(spy);
    click('drawer-close');
    el.querySelector<HTMLElement>('.drawer-scrim')!.click();
    expect(spy).toHaveBeenCalledTimes(2);
  });

  it('hides actions and checklist for non-pending payments', () => {
    setup(makeRow({ status: 'approved' }));
    expect(q('approve')).toBeNull();
    expect(q('reject')).toBeNull();
    expect(q('pv-checklist')).toBeNull();
  });

  it('tracks checklist progress as items are toggled', () => {
    setup();
    const boxes = el.querySelectorAll<HTMLInputElement>('[data-testid="pv-checklist"] input');
    expect(boxes.length).toBe(3);
    boxes[0].click();
    fixture.detectChanges();
    expect(fixture.componentInstance.checkedCount()).toBe(1);
    boxes[0].click();
    fixture.detectChanges();
    expect(fixture.componentInstance.checkedCount()).toBe(0);
  });

  it('renders one entry per paid item', () => {
    setup(
      makeRow({
        items: [
          { label: 'A', amount: 100 },
          { label: 'B', amount: null },
        ],
      }),
    );
    expect(el.querySelectorAll('[data-testid="pv-item"]').length).toBe(2);
  });
});
