import { ComponentFixture, TestBed } from '@angular/core/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { of } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import { InstallmentPaymentService } from '../../../../core/services/installment-payment.service';
import {
  MemberPaymentsService,
  type PaymentSummary,
} from '../../../../core/services/member-payments.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { OtherFeesService } from '../../../../core/services/other-fees.service';
import { PayFlowDialogComponent } from './pay-flow-dialog.component';
import { makeHistoryItem, makeSummary } from './payments.fixtures';

function setup(
  opts: {
    summary?: PaymentSummary;
    preselect?: { kind?: string; fee?: string };
    verifyOn?: boolean;
  } = {},
) {
  const installments = { submit: vi.fn((_p: unknown) => of({ id: 1 })) };
  const payments = {
    submitCostShare: vi.fn((_p: unknown) => of(makeHistoryItem({ kind: 'cost_share' }))),
  };
  const fees = {
    createPayment: vi.fn((_p: unknown) => of({ id: 5 })),
    uploadProof: vi.fn((_id: number, _f: File) => of({})),
  };
  TestBed.configureTestingModule({
    providers: [
      provideTranslateService(),
      { provide: InstallmentPaymentService, useValue: installments },
      { provide: MemberPaymentsService, useValue: payments },
      { provide: OtherFeesService, useValue: fees },
      {
        provide: FeatureFlagService,
        useValue: {
          isEnabled: (k: string) => k === 'pay_verify_other_fees' && opts.verifyOn === true,
        },
      },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(PayFlowDialogComponent);
  fixture.componentRef.setInput('summary', opts.summary ?? makeSummary());
  if (opts.preselect) fixture.componentRef.setInput('preselect', opts.preselect);
  fixture.detectChanges();
  return { fixture, installments, payments, fees };
}

const q = (f: ComponentFixture<unknown>, sel: string) =>
  f.nativeElement.querySelector(sel) as HTMLElement | null;
const text = (f: ComponentFixture<unknown>) => (f.nativeElement as HTMLElement).textContent ?? '';

function click(f: ComponentFixture<unknown>, sel: string): void {
  const el = q(f, sel);
  if (!el) throw new Error(`missing ${sel}`);
  el.click();
  f.detectChanges();
}

function type(f: ComponentFixture<unknown>, sel: string, value: string): void {
  const el = q(f, sel) as HTMLInputElement;
  el.value = value;
  el.dispatchEvent(new Event('input'));
  f.detectChanges();
}

function fillMethodAndRef(f: ComponentFixture<unknown>, method: string, ref: string): void {
  // MFS provider keys live behind the single top-level mfs card.
  click(f, `[data-testid="method-${method === 'bkash' ? 'mfs' : method}"]`);
  type(f, '[data-testid="reference"]', ref);
}

async function flush(f: ComponentFixture<unknown>): Promise<void> {
  await f.whenStable();
  f.detectChanges();
}

describe('PayFlowDialogComponent step 2 template states', () => {
  function toStep2() {
    const ctx = setup();
    click(ctx.fixture, '[data-testid="next"]');
    return ctx;
  }

  it('shows the reference error once the field was touched with an invalid value', () => {
    const { fixture } = toStep2();
    fixture.componentInstance.referenceTouched.set(true);
    fixture.detectChanges();
    expect(q(fixture, '.field-error')).not.toBeNull();
  });

  it('shows the attached proof with a remove button, then the picker again after removing', () => {
    const { fixture } = toStep2();
    const component = fixture.componentInstance;
    fillMethodAndRef(fixture, 'cash', 'R-12345');
    component.proof.set(new File(['x'], 'receipt.png', { type: 'image/png' }));
    fixture.detectChanges();

    expect(text(fixture)).toContain('receipt.png');
    expect(q(fixture, '[data-testid="confirm"]')).not.toBeNull();

    click(fixture, '.pay-flow-file button');
    expect(component.proof()).toBeNull();
    expect(q(fixture, '[data-testid="proof"]')).not.toBeNull();
  });

  it('shows the proof error message', () => {
    const { fixture } = toStep2();
    fixture.componentInstance.proofError.set('bad file');
    fixture.detectChanges();
    expect(text(fixture)).toContain('bad file');
  });

  it('lists recorded, failed-with-reason and failed-without-reason results', () => {
    const { fixture } = toStep2();
    fixture.componentInstance.results.set([
      { ok: true, label: 'A', errorKey: null },
      { ok: false, label: 'B', errorKey: 'member.pay.errors.generic' },
      { ok: false, label: 'C', errorKey: null },
    ] as never);
    fixture.detectChanges();

    expect(fixture.nativeElement.querySelectorAll('[data-testid="results"] li').length).toBe(3);
    expect(fixture.nativeElement.querySelectorAll('li.is-failed').length).toBe(2);
  });

  it('closes on the backdrop only while not submitting', () => {
    const { fixture } = toStep2();
    const closed = vi.fn();
    fixture.componentInstance.closed.subscribe(closed);
    click(fixture, '.modal-backdrop');
    fixture.componentInstance.submitting.set(true);
    click(fixture, '.modal-backdrop');
    expect(closed).toHaveBeenCalledTimes(1);
  });
});
