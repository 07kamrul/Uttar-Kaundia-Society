import { signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import {
  FundControlsService,
  type WelfareFundRequest,
} from '../../../../core/services/fund-controls.service';
import { LanguageService } from '../../../../core/services/language.service';
import { WelfareFundComponent } from './welfare-fund.component';

function request(overrides: Partial<WelfareFundRequest> = {}): WelfareFundRequest {
  return {
    id: 1,
    requestNo: 'WF-1',
    memberId: 2,
    memberName: null,
    memberDisplayId: null,
    requestType: 'medical',
    amountRequested: 1000,
    reason: 'Surgery',
    status: 'approved',
    committeeReason: 'Valid need',
    approvedAmount: 800,
    decidedAt: null,
    disbursedAt: null,
    transactionId: null,
    createdAt: '2026-01-01',
    ...overrides,
  };
}

function setup(list: () => Observable<WelfareFundRequest[]> = () => of([request()])) {
  const service = {
    myWelfareRequests: vi.fn(list),
    applyForWelfareFund: vi.fn((): Observable<unknown> => of({})),
    downloadDecisionLetter: vi.fn((): Observable<Blob> => of(new Blob(['%PDF']))),
  };
  TestBed.configureTestingModule({
    imports: [WelfareFundComponent],
    providers: [
      provideTranslateService(),
      { provide: FundControlsService, useValue: service },
      { provide: LanguageService, useValue: { lang: signal('en') } },
    ],
  });
  const fixture = TestBed.createComponent(WelfareFundComponent);
  fixture.detectChanges();
  return { fixture, component: fixture.componentInstance, el: fixture.nativeElement as HTMLElement, service };
}

afterEach(() => {
  vi.useRealTimers();
  vi.restoreAllMocks();
});

describe('WelfareFundComponent list', () => {
  it('shows the loader while loading', () => {
    const { el } = setup(() => NEVER);
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('shows the error with retry that reloads', () => {
    const { el, service, fixture } = setup(() => throwError(() => new Error('x')));
    service.myWelfareRequests.mockReturnValue(of([]));
    (el.querySelector('.retry-btn') as HTMLButtonElement).click();
    fixture.detectChanges();
    expect(service.myWelfareRequests).toHaveBeenCalledTimes(2);
    expect(el.textContent).toContain('welfareFund.empty');
  });

  it('renders requests of every status with notes and letter buttons', () => {
    const { el } = setup(() =>
      of([
        request(),
        request({ id: 2, status: 'rejected', approvedAmount: null, committeeReason: null, requestType: 'emergency' }),
        request({ id: 3, status: 'submitted', approvedAmount: null, requestType: 'education' }),
        request({ id: 4, status: 'under_review', approvedAmount: null, requestType: 'other' }),
        request({ id: 5, status: 'disbursed' }),
      ]),
    );
    expect(el.querySelectorAll('article').length).toBe(5);
    expect(el.querySelectorAll('.gov-item-note').length).toBe(4);
    expect(el.querySelectorAll('article .btn-sm').length).toBe(3);
  });
});

describe('WelfareFundComponent apply', () => {
  it('picks a type card', () => {
    const { el, component } = setup();
    el.querySelectorAll<HTMLButtonElement>('.wf-type-card')[2].click();
    expect(component.formType).toBe('education');
  });

  it('ignores invalid input', () => {
    const { component, service } = setup();
    component.apply();
    component.formAmount = 0;
    component.formReason = 'x';
    component.apply();
    component.formAmount = 5;
    component.formReason = '  ';
    component.apply();
    expect(service.applyForWelfareFund).not.toHaveBeenCalled();
  });

  it('does not double-submit while saving', () => {
    const { component, service } = setup();
    service.applyForWelfareFund.mockReturnValue(NEVER);
    component.formAmount = 5;
    component.formReason = 'r';
    component.apply();
    component.apply();
    expect(service.applyForWelfareFund).toHaveBeenCalledTimes(1);
  });

  it('submits, resets and shows success', () => {
    const { component, service, el, fixture } = setup();
    component.formAmount = 500;
    component.formReason = ' need ';
    component.apply();
    fixture.detectChanges();
    expect(service.applyForWelfareFund).toHaveBeenCalledWith('medical', 500, 'need');
    expect(component.formAmount).toBeNull();
    expect(el.querySelector('.gov-success')).not.toBeNull();
    expect(service.myWelfareRequests).toHaveBeenCalledTimes(2);
  });

  it.each([
    [{ error: { detail: 'Limit reached' } }, 'Limit reached'],
    [null, 'welfareFund.applyError'],
  ])('shows apply error for %o', (err, expected) => {
    const { component, service, el, fixture } = setup();
    service.applyForWelfareFund.mockReturnValue(throwError(() => err));
    component.formAmount = 5;
    component.formReason = 'r';
    component.apply();
    fixture.detectChanges();
    expect(el.querySelector('.field-error')?.textContent).toContain(expected);
  });
});

describe('WelfareFundComponent letters and helpers', () => {
  it('downloads the decision letter', () => {
    vi.useFakeTimers();
    const create = vi.fn(() => 'blob:x');
    const revoke = vi.fn();
    Object.assign(URL, { createObjectURL: create, revokeObjectURL: revoke });
    const click = vi.spyOn(HTMLAnchorElement.prototype, 'click').mockImplementation(() => undefined);
    const { el } = setup();
    (el.querySelector('article .btn-sm') as HTMLButtonElement).click();
    expect(click).toHaveBeenCalled();
    vi.advanceTimersByTime(1000);
    expect(revoke).toHaveBeenCalledWith('blob:x');
  });

  it.each([
    [{ error: { detail: 'Not ready' } }, 'Not ready'],
    [{}, 'welfareFund.letterError'],
  ])('shows letter error for %o', (err, expected) => {
    const { component, service, el, fixture } = setup();
    service.downloadDecisionLetter.mockReturnValue(throwError(() => err));
    component.downloadLetter(request());
    fixture.detectChanges();
    expect(el.querySelector('[role="alert"]')?.textContent).toContain(expected);
  });

  it('maps tones, labels and digits', () => {
    const { component } = setup();
    expect(component.requestTone('rejected')).toBe('bad');
    expect(component.requestTone('under_review')).toBe('warn');
    expect(component.requestTone('submitted')).toBe('neutral');
    expect(component.typeLabel('medical')).toBe('medical');
    expect(component.digits(12)).toBe('12');
  });
});
