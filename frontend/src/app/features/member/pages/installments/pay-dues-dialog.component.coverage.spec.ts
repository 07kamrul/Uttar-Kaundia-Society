import { ChangeDetectorRef } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { Observable } from 'rxjs';
import { afterEach, vi } from 'vitest';
import {
  InstallmentPaymentService,
  type PayableSummary,
  type PaymentAccount,
} from '../../../../core/services/installment-payment.service';
import { PayDuesDialogComponent } from './pay-dues-dialog.component';

const bkashAccount: PaymentAccount = {
  id: 11,
  type: 'mfs',
  method: 'bkash',
  displayOrder: 1,
  label: 'বিকাশ পার্সোনাল',
  bankName: null,
  branchName: null,
  accountName: null,
  accountNumber: null,
  routingNumber: null,
  provider: 'bkash',
  mfsNumber: '01700000000',
  accountKind: 'personal',
  accountHolder: null,
  instructions: null,
  qrImageUrl: null,
};

const bankAccount: PaymentAccount = {
  id: 12,
  type: 'bank',
  method: 'bank',
  displayOrder: 1,
  label: 'সোনালী ব্যাংক',
  bankName: null,
  branchName: null,
  accountName: null,
  accountNumber: '1000001',
  routingNumber: null,
  provider: null,
  mfsNumber: null,
  accountKind: null,
  accountHolder: null,
  instructions: null,
  qrImageUrl: null,
};

const summary: PayableSummary = {
  due: [
    { id: 1, year: 2026, month: 7, amount: 200 },
    { id: 2, year: 2026, month: 8, amount: 200 },
    { id: 3, year: 2026, month: 9, amount: 250 },
  ],
  pendingInstallmentIds: [3],
  totalDue: 400,
  accounts: [bkashAccount, bankAccount],
  payments: [],
};


function render(fixture: ComponentFixture<PayDuesDialogComponent>) {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

function setupFixture(submit = vi.fn()) {
  TestBed.configureTestingModule({
    imports: [PayDuesDialogComponent],
    providers: [provideTranslateService(), { provide: InstallmentPaymentService, useValue: { submit } }],
  });
  const fixture = TestBed.createComponent(PayDuesDialogComponent);
  fixture.componentRef.setInput('summary', summary);
  fixture.detectChanges();
  return { fixture, component: fixture.componentInstance, el: fixture.nativeElement as HTMLElement };
}

afterEach(() => vi.useRealTimers());

describe('PayDuesDialogComponent template steps', () => {
  it('renders step 1 with the month list, oldest marker and error banner', () => {
    const { fixture, component, el } = setupFixture();
    component.error.set('server said no');
    render(fixture);

    expect(el.querySelectorAll('.pay-month').length).toBe(2);
    expect(el.querySelector('.pay-oldest')).not.toBeNull();
    expect(el.textContent).toContain('server said no');

    (el.querySelector('.pay-month input') as HTMLInputElement).dispatchEvent(new Event('change'));
    (el.querySelector('.pay-select-head button') as HTMLButtonElement).click();
    expect(component.allSelected).toBe(true);
  });

  it('renders step 2 with method buttons, instructions and copy feedback', async () => {
    vi.useFakeTimers();
    Object.defineProperty(navigator, 'clipboard', {
      configurable: true,
      value: { writeText: vi.fn(() => Promise.resolve()) },
    });
    const { fixture, component, el } = setupFixture();
    component.goTo(2);
    render(fixture);

    expect(el.querySelectorAll('.pay-method').length).toBeGreaterThan(0);
    expect(el.querySelector('.pay-instructions')).not.toBeNull();
    (el.querySelectorAll('.pay-method')[1] as HTMLButtonElement)?.click();
    const copyButtons = el.querySelectorAll('.pay-instruction-row button');
    (copyButtons[0] as HTMLButtonElement).click();
    await vi.advanceTimersByTimeAsync(0);
    render(fixture);
    (copyButtons[1] as HTMLButtonElement).click();
    await vi.advanceTimersByTimeAsync(0);
    render(fixture);
    expect(el.textContent).toContain('member.payDues.copied');
    await vi.advanceTimersByTimeAsync(5000);
    expect(component.copied()).toBe('');

    (el.querySelector('.pay-footer .btn-secondary') as HTMLButtonElement).click();
    expect(component.step()).toBe(1);
  });

  it('renders step 3 with field errors, proof error and the submitting spinner', () => {
    const { fixture, component, el } = setupFixture(vi.fn(() => new Observable<never>()));
    component.goTo(2);
    component.goTo(3);
    render(fixture);
    expect(el.querySelector('#payRef')).not.toBeNull();

    component.refTouched = true;
    component.transactionRef = '';
    component.proofError = 'bad proof';
    render(fixture);
    expect(el.textContent).toContain('member.payDues.transactionRefError');
    expect(el.textContent).toContain('bad proof');

    component.proofError = '';
    component.transactionRef = 'TRX12345';
    component.submit();
    render(fixture);
    expect(el.querySelector('.spinner')).not.toBeNull();
  });

  it('closes on backdrop click and on the close button', () => {
    const { component, el } = setupFixture();
    const closed = vi.fn();
    component.closed.subscribe(closed);

    (el.querySelector('.modal-backdrop') as HTMLElement).click();
    (el.querySelector('.pay-head button') as HTMLButtonElement).click();
    (el.querySelector('.pay-dialog') as HTMLElement).click();

    expect(closed).toHaveBeenCalledTimes(2);
  });
});
