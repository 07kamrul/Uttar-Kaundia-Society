import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, throwError, type Observable } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import { AdminTodayService, type AdminToday } from '../../../../core/services/admin-today.service';
import { AdminTodayComponent, sortTodayCards, todayCards } from './admin-today.component';

const TODAY: AdminToday = {
  asOf: '2026-12-15T10:00:00Z',
  applications: { registrationsPending: 4, membershipApplicationsOpen: 2, total: 6 },
  needsDag: 1,
  paymentVerifications: { installment: 3, costShare: 1, otherFee: 0, total: 4 },
  complaints: { open: 5, overdue: 2, dueSoon: 1 },
  propertyRequests: { pending: 0 },
  boundaries: { pending: 3 },
  committeeTerms: { expiringSoon: 2, expired: 1, windowDays: 30 },
  phoneFixes: { open: 1 },
};

function render(today$: Observable<AdminToday> = of(TODAY)) {
  const today = vi.fn(() => today$);
  TestBed.configureTestingModule({
    imports: [AdminTodayComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: AdminTodayService, useValue: { today } },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(AdminTodayComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return { fixture, el, today };
}

describe('todayCards', () => {
  it('builds one card per available section and skips null ones', () => {
    const cards = todayCards(TODAY);
    expect(cards.map((c) => c.key)).toEqual([
      'applications',
      'needs-dag',
      'payments',
      'complaints',
      'property-requests',
      'boundaries',
      'committee-terms',
      'phone-fixes',
    ]);
    const applications = cards[0]!;
    expect(applications.count).toBe(6);
    expect(applications.query).toEqual({ tab: 'registrations' });
    expect(applications.breakdown?.map((b) => b.key)).toContain(
      'adminConsole.today.breakdown.registrations',
    );
    expect(cards.find((c) => c.key === 'payments')!.count).toBe(4);
    expect(cards.find((c) => c.key === 'committee-terms')!.count).toBe(3);
  });

  it('routes to the membership tab when registrations are unknown', () => {
    const cards = todayCards({
      ...TODAY,
      applications: { registrationsPending: null, membershipApplicationsOpen: 1, total: 1 },
    });
    expect(cards[0]!.query).toEqual({ tab: 'membership' });
  });

  it('renders an empty card list when every section is null', () => {
    const empty: AdminToday = {
      asOf: TODAY.asOf,
      applications: null,
      needsDag: null,
      paymentVerifications: null,
      complaints: null,
      propertyRequests: null,
      boundaries: null,
      committeeTerms: null,
      phoneFixes: null,
    };
    expect(todayCards(empty)).toEqual([]);
  });
});

describe('sortTodayCards', () => {
  it('puts late work first, then waiting queues, stable otherwise', () => {
    const cards = todayCards(TODAY);
    const sorted = sortTodayCards(cards);
    expect(sorted[0]!.key).toBe('complaints'); // overdue: 2
    expect(sorted[1]!.key).toBe('committee-terms'); // overdue: 1
    // Original order is preserved among cards with equal urgency.
    const simple = sortTodayCards(
      cards.filter((c) => ['applications', 'payments', 'phone-fixes'].includes(c.key)),
    );
    expect(simple.map((c) => c.key)).toEqual(['applications', 'payments', 'phone-fixes']);
  });
});

describe('AdminTodayComponent', () => {
  it('shows the cards with the sections that have work', () => {
    const { fixture, el } = render();
    expect(fixture.componentRef.instance.state()).toBe('ready');
    expect(fixture.componentRef.instance.cards().length).toBe(8);
    expect(fixture.componentRef.instance.isEmpty()).toBe(false);
    expect(el.textContent).toContain('আজকের কাজ');
    expect(el.textContent).toContain('দেরি হয়েছে'); // the complaints card is overdue
  });

  it('shows the error state when the summary fails to load', () => {
    const { fixture } = render(throwError(() => new Error('x')));
    expect(fixture.componentRef.instance.state()).toBe('error');
    expect(fixture.componentRef.instance.cards()).toEqual([]);
  });

  it('reloads on demand', () => {
    const { fixture, today } = render();
    expect(today).toHaveBeenCalledTimes(1);
    fixture.componentRef.instance.load();
    expect(today).toHaveBeenCalledTimes(2);
    expect(fixture.componentRef.instance.state()).toBe('ready');
  });
});
