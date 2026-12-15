import { ChangeDetectorRef } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { ActivatedRoute, convertToParamMap } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import {
  OtherFeeHistoryPage,
  OtherFeePayment,
  OtherFeesService,
  OtherFeeType,
} from '../../../../core/services/other-fees.service';
import { OtherFeesComponent } from './other-fees.component';

function feeType(overrides: Partial<OtherFeeType> = {}): OtherFeeType {
  return {
    key: 'admission',
    label: 'Admission',
    calculation: 'fixed',
    amount: 500,
    unit: null,
    payOnce: false,
    alreadyPaid: null,
    headFee: null,
    additionalHeadFee: null,
    ...overrides,
  };
}

const PICNIC = feeType({
  key: 'picnic',
  calculation: 'picnic',
  amount: null,
  headFee: 300,
  additionalHeadFee: 200,
});
const DONATION = feeType({ key: 'donation_fund', calculation: 'variable', amount: null });

function payment(overrides: Partial<OtherFeePayment> = {}): OtherFeePayment {
  return {
    id: 1,
    source: 'fee',
    feeType: 'admission',
    amount: 500,
    paymentDate: '2026-01-01',
    additionalHeads: null,
    receiptNo: 'R1',
    paymentMethod: 'Cash',
    note: null,
    createdAt: '2026-01-01T00:00:00Z',
    status: 'approved',
    rejectionReason: null,
    proofUrl: null,
    ...overrides,
  };
}

function page(items: OtherFeePayment[], total = items.length): OtherFeeHistoryPage {
  return {
    items,
    total,
    page: 1,
    pageSize: 10,
    summary: { totalPaid: 500, byType: { admission: 500, legacy_fee: 100 } },
  };
}

interface Options {
  types?: () => Observable<OtherFeeType[]>;
  payments?: () => Observable<OtherFeeHistoryPage>;
  create?: () => Observable<OtherFeePayment>;
  preselect?: string | null;
  verifyOn?: boolean;
}

function setup(opts: Options = {}) {
  const service = {
    getFeeTypes: vi.fn(opts.types ?? (() => of([feeType(), PICNIC, DONATION]))),
    getPayments: vi.fn(opts.payments ?? (() => of(page([payment()])))),
    createPayment: vi.fn(opts.create ?? (() => of(payment({ amount: 700 })))),
  };
  TestBed.configureTestingModule({
    imports: [OtherFeesComponent],
    providers: [
      provideTranslateService(),
      { provide: OtherFeesService, useValue: service },
      { provide: FeatureFlagService, useValue: { isEnabled: () => opts.verifyOn ?? false } },
      {
        provide: ActivatedRoute,
        useValue: {
          snapshot: {
            queryParamMap: convertToParamMap(opts.preselect ? { type: opts.preselect } : {}),
          },
        },
      },
    ],
  });
  const fixture = TestBed.createComponent(OtherFeesComponent);
  fixture.detectChanges();
  return {
    fixture,
    component: fixture.componentInstance,
    el: fixture.nativeElement as HTMLElement,
    service,
  };
}

function rerender(fixture: ComponentFixture<OtherFeesComponent>): void {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

afterEach(() => vi.restoreAllMocks());

describe('OtherFeesComponent fee types', () => {
  it('shows the loading hint while fee types load', () => {
    const { el } = setup({ types: () => NEVER });
    expect(el.textContent).toContain('member.otherFees.loadingRates');
  });

  it('shows not-configured message on 404', () => {
    const { el } = setup({ types: () => throwError(() => ({ status: 404 })) });
    expect(el.textContent).toContain('member.otherFees.notConfigured');
  });

  it('shows access-denied message on 403', () => {
    const { el } = setup({ types: () => throwError(() => ({ status: 403 })) });
    expect(el.textContent).toContain('member.otherFees.accessDenied');
  });

  it('shows a retry button on generic error and reloads on click', () => {
    const { el, service } = setup({ types: () => throwError(() => ({ status: 500 })) });
    service.getFeeTypes.mockReturnValue(of([feeType()]));
    (el.querySelector('.of-retry') as HTMLButtonElement).click();
    expect(service.getFeeTypes).toHaveBeenCalledTimes(2);
  });

  it('preselects the type from the query string', () => {
    const { component } = setup({ preselect: 'picnic' });
    expect(component.selectedType()).toBe('picnic');
  });

  it('falls back to the first type when the preselect is unknown', () => {
    const { component } = setup({ preselect: 'nope' });
    expect(component.selectedType()).toBe('admission');
  });

  it('selects nothing when there are no types', () => {
    const { component } = setup({ types: () => of([]) });
    expect(component.selectedType()).toBeNull();
  });

  it('renders the fixed amount read-only with its breakdown', () => {
    const { el } = setup();
    const input = el.querySelector('#otherFeesAmount') as HTMLInputElement;
    expect(input.readOnly).toBe(true);
    expect(input.value).toBe('৳ 500');
    expect(el.querySelector('.breakdown')?.textContent).toContain('1 × ৳ 500');
  });

  it('shows a dash for a fixed type without an amount', () => {
    const { el } = setup({ types: () => of([feeType({ amount: null })]) });
    expect((el.querySelector('#otherFeesAmount') as HTMLInputElement).value).toBe('—');
    expect(el.querySelector('.breakdown')).toBeNull();
  });

  it('shows the paid card for a pay-once type already paid', () => {
    const { el, component } = setup({
      types: () => of([feeType({ payOnce: true, alreadyPaid: true })]),
    });
    expect(el.querySelector('.paid-card')).not.toBeNull();
    expect(component.canSubmit).toBe(false);
  });

  it('reloads fee types on date change but not on an empty date', () => {
    const { component, service } = setup();
    component.onDateChange('2026-02-01');
    component.onDateChange('');
    expect(service.getFeeTypes).toHaveBeenCalledTimes(2);
    expect(service.getFeeTypes).toHaveBeenLastCalledWith('2026-02-01');
  });
});

describe('OtherFeesComponent picnic', () => {
  it('steps heads within bounds and renders label rows and breakdown', () => {
    const { el, component, fixture } = setup({ preselect: 'picnic' });
    component.decrementHeads();
    expect(component.additionalHeads()).toBe(0);
    component.incrementHeads();
    component.incrementHeads();
    rerender(fixture);
    expect(component.labels.length).toBe(2);
    expect(el.querySelector('#headName1')).not.toBeNull();
    expect(el.querySelector('.breakdown')?.textContent).toContain('2 × ৳ 200 = ৳ 400');
    expect(component.breakdown()?.total).toBe(700);
    component.decrementHeads();
    expect(component.labels.length).toBe(1);
  });

  it('clamps typed head counts and ignores non-numbers', () => {
    const { component } = setup({ preselect: 'picnic' });
    component.onHeadsInput('99');
    expect(component.additionalHeads()).toBe(20);
    component.onHeadsInput('abc');
    expect(component.additionalHeads()).toBe(0);
    component.setHeads(-5);
    expect(component.additionalHeads()).toBe(0);
  });

  it('blocks submit until every head has a name', () => {
    const { component } = setup({ preselect: 'picnic' });
    component.setHeads(1);
    expect(component.canSubmit).toBe(false);
    component.labels[0].name = 'Rina';
    expect(component.canSubmit).toBe(true);
  });

  it('returns no breakdown when picnic rates are missing', () => {
    const { component } = setup({
      types: () => of([{ ...PICNIC, headFee: null }]),
    });
    expect(component.breakdown()).toBeNull();
  });

  it('submits heads and people for picnic', () => {
    const { component, service } = setup({ preselect: 'picnic' });
    component.setHeads(1);
    component.labels[0] = { name: ' Rina ', relation: 'spouse' };
    component.submit();
    expect(service.createPayment).toHaveBeenCalledWith(
      expect.objectContaining({
        feeType: 'picnic',
        additionalHeads: 1,
        additionalPeople: [{ name: 'Rina', relation: 'spouse' }],
        amount: undefined,
      }),
    );
    expect(component.additionalHeads()).toBe(0);
  });
});

describe('OtherFeesComponent variable submit', () => {
  it('requires a positive amount and renders the note field', () => {
    const { el, component, fixture } = setup({ preselect: 'donation_fund' });
    rerender(fixture);
    expect(el.querySelector('#otherFeesNote')).not.toBeNull();
    expect(component.amountValid).toBe(false);
    component.amount = 0;
    expect(component.amountValid).toBe(false);
    component.amount = 100;
    expect(component.canSubmit).toBe(true);
  });

  it('submits trimmed values and shows success', () => {
    const { el, component, fixture, service } = setup({ preselect: 'donation_fund' });
    component.amount = 150;
    component.receiptNo = '  ';
    component.note = ' hi ';
    component.submit();
    rerender(fixture);
    expect(service.createPayment).toHaveBeenCalledWith(
      expect.objectContaining({ amount: 150, receiptNo: undefined, note: 'hi' }),
    );
    expect(component.amount).toBeNull();
    expect(el.querySelector('.success-box')).not.toBeNull();
    expect(service.getPayments).toHaveBeenCalledTimes(2);
  });

  it('does nothing when the form is invalid', () => {
    const { component, service } = setup({ preselect: 'donation_fund' });
    component.submit();
    expect(service.createPayment).not.toHaveBeenCalled();
  });

  it('shows the spinner while saving', () => {
    const { el, component, fixture } = setup({ create: () => NEVER });
    component.submit();
    rerender(fixture);
    expect(el.querySelector('.of-spinner')).not.toBeNull();
  });

  it.each([
    [{ error: { detail: 'Bad ref' } }, 'Bad ref'],
    [{ error: { detail: { message: 'Dup' } } }, 'Dup'],
    [{}, 'member.otherFees.saveError'],
  ])('shows form error for %o', (err, expected) => {
    const { el, component, fixture } = setup({ create: () => throwError(() => err) });
    component.submit();
    rerender(fixture);
    expect(component.formError).toBe(expected);
    expect(el.textContent).toContain(expected);
  });

  it('does not submit when rates are missing', () => {
    const { component, service } = setup({ types: () => of([]) });
    component.submit();
    expect(component.amountValid).toBe(false);
    expect(service.createPayment).not.toHaveBeenCalled();
  });
});

describe('OtherFeesComponent history', () => {
  it('shows the loader while history loads', () => {
    const { el } = setup({ payments: () => NEVER });
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('shows the history error', () => {
    const { el } = setup({ payments: () => throwError(() => new Error('x')) });
    expect(el.textContent).toContain('member.otherFees.historyLoadFailed');
  });

  it('renders rows, summary chips and status column when verification is on', () => {
    const { el } = setup({
      verifyOn: true,
      payments: () =>
        of(
          page([
            payment(),
            payment({
              id: 2,
              feeType: 'picnic',
              additionalHeads: 2,
              receiptNo: null,
              paymentMethod: null,
            }),
            payment({
              id: 3,
              feeType: 'other',
              note: 'memo',
              status: 'rejected',
              rejectionReason: 'no',
            }),
            payment({ id: 4, feeType: 'other' }),
          ]),
        ),
    });
    expect(el.querySelectorAll('tbody tr').length).toBe(4);
    expect(el.querySelectorAll('[data-testid="fee-status"]').length).toBe(4);
    expect(el.querySelectorAll('.summary-chip').length).toBe(3);
    const text = el.textContent ?? '';
    expect(text).toContain('member.otherFees.detailsAdmission');
    expect(text).toContain('member.otherFees.detailsHeads');
    expect(text).toContain('memo');
    expect(text).toContain('Legacy Fee');
  });

  it('shows the empty state and the filtered empty state', () => {
    const { el, component, fixture } = setup({ payments: () => of(page([], 0)) });
    expect(el.textContent).toContain('member.otherFees.emptyState');
    expect(el.querySelector('.of-pagination')).toBeNull();
    component.filterFeeType = 'admission';
    rerender(fixture);
    expect(el.textContent).toContain('member.otherFees.emptyStateFiltered');
  });

  it('paginates within bounds', () => {
    const { el, component, service, fixture } = setup({
      payments: () => of(page([payment()], 25)),
    });
    expect(component.totalPages()).toBe(3);
    expect(el.querySelector('.of-pagination')).not.toBeNull();
    component.goToPage(0);
    component.goToPage(1);
    component.goToPage(4);
    expect(service.getPayments).toHaveBeenCalledTimes(1);
    const buttons = el.querySelectorAll<HTMLButtonElement>('.of-pagination button');
    buttons[1].click();
    rerender(fixture);
    expect(component.historyPage).toBe(2);
    el.querySelectorAll<HTMLButtonElement>('.of-pagination button')[0].click();
    expect(component.historyPage).toBe(1);
  });

  it('applies and resets filters', () => {
    const { el, component, service } = setup();
    component.filterFeeType = 'admission';
    component.filterFrom.set('2026-01-01');
    component.filterTo.set('2026-02-01');
    component.historyPage = 3;
    const buttons = el.querySelectorAll<HTMLButtonElement>('.history-filters button');
    const apply = [...buttons].find((b) => b.textContent?.includes('filterApply'))!;
    const reset = [...buttons].find((b) => b.textContent?.includes('filterReset'))!;
    apply.click();
    expect(service.getPayments).toHaveBeenLastCalledWith({
      feeType: 'admission',
      dateFrom: '2026-01-01',
      dateTo: '2026-02-01',
      page: 1,
      pageSize: 10,
    });
    reset.click();
    expect(component.filterFeeType).toBe('');
    expect(service.getPayments).toHaveBeenLastCalledWith(
      expect.objectContaining({ feeType: undefined, dateFrom: undefined }),
    );
  });

  it('exposes filter keys from types and history', () => {
    const { component } = setup();
    expect(component.filterTypeKeys()).toEqual([
      'admission',
      'picnic',
      'donation_fund',
      'legacy_fee',
    ]);
  });
});
