import { TestBed } from '@angular/core/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { of } from 'rxjs';
import { afterEach, describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import { ConfigListService } from '../../../../core/services/config-list.service';
import { CostSharePaymentService } from '../../../../core/services/cost-share-payment.service';
import {
  FeatureFlagService,
  type FeatureFlagKey,
} from '../../../../core/services/feature-flag.service';
import {
  InstallmentPaymentService,
  type AdminInstallmentPayment,
} from '../../../../core/services/installment-payment.service';
import { OtherFeeVerificationService } from '../../../../core/services/other-fee-verification.service';
import { PaymentVerificationsComponent } from './payment-verifications.component';

const inst = (
  id: number,
  amount: number,
  ref: string,
  method: string,
  proofUrl: string | null = null,
) =>
  ({
    id,
    memberId: id,
    memberName: `সদস্য ${id}`,
    memberDisplayId: `KAM-${id}`,
    method,
    transactionRef: ref,
    paymentAccountSnapshot: null,
    senderAccount: '01700000000',
    amount,
    paidOn: '2026-10-28',
    proofUrl,
    note: null,
    status: 'pending',
    rejectionReason: null,
    reviewedAt: null,
    createdAt: '2026-10-29T00:00:00Z',
    installments: [
      { id: 40 + id, year: 2026, month: 10, amount: amount / 2 },
      { id: 50 + id, year: 2026, month: 11, amount: amount / 2 },
    ],
  }) as AdminInstallmentPayment;

const ROWS = [
  inst(1, 600, 'BKA9X42P10', 'bkash', '/uploads/a.jpg'),
  inst(2, 1200, 'NGD7712M09', 'nagad'),
];

function setup(flags: FeatureFlagKey[] = ['admin_bulk_verify']) {
  const installments = {
    listForAdmin: vi.fn((_s?: string) => of(ROWS)),
    approve: vi.fn(() => of({})),
    reject: vi.fn(() => of({})),
  };
  const shares = {
    listForAdmin: vi.fn(() => of([])),
    approve: vi.fn(() => of({})),
    reject: vi.fn(() => of({})),
    pendingCounts: vi.fn(() => of({ installment: 2, costShare: 0, total: 2 })),
    bulkApprove: vi.fn(),
  };
  TestBed.configureTestingModule({
    providers: [
      provideTranslateService(),
      { provide: InstallmentPaymentService, useValue: installments },
      { provide: CostSharePaymentService, useValue: shares },
      {
        provide: OtherFeeVerificationService,
        useValue: { listForAdmin: () => of([]), approve: () => of({}), reject: () => of({}) },
      },
      {
        provide: FeatureFlagService,
        useValue: { isEnabled: (k: FeatureFlagKey) => flags.includes(k) },
      },
      { provide: ConfigListService, useValue: { getItems: () => of([]) } },
    ],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const f = TestBed.createComponent(PaymentVerificationsComponent);
  f.detectChanges();
  const el = f.nativeElement as HTMLElement;
  const q = (sel: string) => el.querySelector(sel) as HTMLElement | null;
  const click = (sel: string) => {
    (q(sel) as HTMLElement).click();
    f.detectChanges();
  };
  const type = (sel: string, value: string) => {
    const box = q(sel) as HTMLInputElement | HTMLTextAreaElement;
    box.value = value;
    box.dispatchEvent(new Event('input'));
    f.detectChanges();
  };
  return { f, el, q, click, type, installments };
}

afterEach(() => vi.restoreAllMocks());

describe('PaymentVerificationsComponent queue table', () => {
  it('shows each row with member, amount, method label, monospace TrxID and a proof thumbnail', () => {
    const { q, el } = setup();
    const row = q('[data-testid="row-installment-1"]') as HTMLElement;
    expect(row.textContent).toContain('সদস্য 1');
    expect(row.textContent).toContain('KAM-1');
    expect(row.textContent).toContain('৬০০');
    expect(row.textContent).toContain('বিকাশ');
    expect(row.querySelector('.pv-trx')?.textContent).toContain('BKA9X42P10');
    expect(row.querySelector('img.pv-thumb')?.getAttribute('src')).toBe('/uploads/a.jpg');
    expect(el.querySelectorAll('[data-testid^="row-"]').length).toBe(2);
  });

  it('filters the loaded rows by search text (name, member ID or TrxID)', () => {
    const { el, type } = setup();
    type('[data-testid="pv-search"]', 'ngd77');
    const rows = el.querySelectorAll('[data-testid^="row-"]');
    expect(rows.length).toBe(1);
    expect(rows[0].getAttribute('data-testid')).toBe('row-installment-2');
  });

  it('filters by method chip and shows a no-match message when nothing fits', () => {
    const { el, click, q } = setup();
    click('[data-testid="method-bkash"]');
    expect(el.querySelectorAll('[data-testid^="row-"]').length).toBe(1);
    expect(q('[data-testid="method-bkash"]')?.getAttribute('aria-pressed')).toBe('true');
    click('[data-testid="method-rocket"]');
    expect(el.querySelectorAll('[data-testid^="row-"]').length).toBe(0);
    expect(q('[data-testid="pv-no-match"]')).not.toBeNull();
    click('[data-testid="method-all"]');
    expect(el.querySelectorAll('[data-testid^="row-"]').length).toBe(2);
  });
});

describe('PaymentVerificationsComponent copy TrxID', () => {
  it('copies the TrxID to the clipboard and confirms it', async () => {
    const writeText = vi.fn(() => Promise.resolve());
    Object.defineProperty(navigator, 'clipboard', { value: { writeText }, configurable: true });
    const { f, q, click } = setup();
    click('[data-testid="copy-installment-1"]');
    await Promise.resolve();
    await Promise.resolve();
    f.detectChanges();
    expect(writeText).toHaveBeenCalledWith('BKA9X42P10');
    expect(q('[data-testid="copy-status"]')?.textContent).toContain(
      bn.admin.paymentVerifications.copied,
    );
  });

  it('says so when the clipboard is not available', async () => {
    Object.defineProperty(navigator, 'clipboard', { value: undefined, configurable: true });
    const { f, q, click } = setup();
    click('[data-testid="copy-installment-1"]');
    await Promise.resolve();
    f.detectChanges();
    expect(q('[data-testid="copy-status"]')?.textContent).toContain(
      bn.admin.paymentVerifications.copyFailed,
    );
  });
});

describe('PaymentVerificationsComponent bulk bar', () => {
  it('shows the selected count and total and clears the selection', () => {
    const { q, click } = setup();
    click('[data-testid="select-installment-1"]');
    click('[data-testid="select-installment-2"]');
    const bar = q('[data-testid="bulk-bar"]') as HTMLElement;
    expect(bar.textContent).toContain('২টি নির্বাচিত');
    expect(bar.textContent).toContain('১,৮০০');
    click('[data-testid="bulk-clear"]');
    expect(q('[data-testid="bulk-bar"]')).toBeNull();
    expect((q('[data-testid="select-installment-1"]') as HTMLInputElement).checked).toBe(false);
  });

  it('select-all in the header picks every visible pending row', () => {
    const { q, click, type } = setup();
    type('[data-testid="pv-search"]', 'BKA9');
    click('[data-testid="select-all"]');
    expect((q('[data-testid="bulk-bar"]') as HTMLElement).textContent).toContain('১টি নির্বাচিত');
  });
});

describe('PaymentVerificationsComponent detail drawer', () => {
  it('opens with the key facts, the paid items and the proof viewer', () => {
    const { q, click } = setup();
    click('[data-testid="review-installment-1"]');
    const drawer = q('[data-testid="pv-drawer"]') as HTMLElement;
    expect(drawer.getAttribute('role')).toBe('dialog');
    expect(drawer.textContent).toContain('BKA9X42P10');
    expect(drawer.textContent).toContain('01700000000');
    expect(drawer.querySelectorAll('[data-testid="pv-item"]').length).toBe(2);
    expect(drawer.querySelector('a[href="/uploads/a.jpg"]')?.getAttribute('target')).toBe('_blank');
  });

  it('zooms and rotates the proof image', () => {
    const { q, click } = setup();
    click('[data-testid="review-installment-1"]');
    click('[data-testid="proof-zoom-in"]');
    click('[data-testid="proof-rotate"]');
    const img = q('[data-testid="proof-image"]') as HTMLImageElement;
    expect(img.style.transform).toContain('scale(1.5)');
    expect(img.style.transform).toContain('rotate(90deg)');
    click('[data-testid="proof-zoom-out"]');
    expect(img.style.transform).toContain('scale(1)');
  });

  it('has a checklist aid that is labelled as not saved and resets for another payment', () => {
    const { f, q, click, el } = setup();
    click('[data-testid="review-installment-1"]');
    expect(q('[data-testid="pv-checklist"]')?.textContent).toContain(
      bn.admin.paymentVerifications.checklist.aidNote,
    );
    const boxes = () =>
      el.querySelectorAll<HTMLInputElement>('[data-testid="pv-checklist"] input[type="checkbox"]');
    expect(boxes().length).toBe(3);
    boxes()[0].click();
    boxes()[1].click();
    f.detectChanges();
    expect(q('[data-testid="pv-checklist-progress"]')?.textContent).toContain('২/৩');
    click('[data-testid="drawer-close"]');
    expect(q('[data-testid="pv-drawer"]')).toBeNull();
    click('[data-testid="review-installment-2"]');
    expect([...boxes()].some((b) => b.checked)).toBe(false);
  });

  it('accepts from the drawer and closes it', () => {
    const { q, click, installments } = setup();
    click('[data-testid="review-installment-1"]');
    click('[data-testid="approve"]');
    expect(installments.approve).toHaveBeenCalledWith(1);
    expect(q('[data-testid="pv-drawer"]')).toBeNull();
    expect(q('[data-testid="row-installment-1"]')).toBeNull();
  });

  it('requires a reason before rejecting', () => {
    const { q, click, type, installments } = setup();
    click('[data-testid="review-installment-1"]');
    click('[data-testid="reject"]');
    const confirm = () => q('[data-testid="confirm-reject"]') as HTMLButtonElement;
    expect(confirm().disabled).toBe(true);
    type('#rejectReason', '  ');
    expect(confirm().disabled).toBe(true);
    confirm().click();
    expect(installments.reject).not.toHaveBeenCalled();
    type('#rejectReason', 'TrxID মিলছে না');
    expect(confirm().disabled).toBe(false);
    confirm().click();
    expect(installments.reject).toHaveBeenCalledWith(1, 'TrxID মিলছে না');
  });
});
