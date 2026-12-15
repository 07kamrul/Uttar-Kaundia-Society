import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, throwError, type Observable } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import type { EventItem, Notice } from '../../../../core/models/content.model';
import { AuthService } from '../../../../core/services/auth.service';
import { ContentService } from '../../../../core/services/content.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { InstallmentPaymentService } from '../../../../core/services/installment-payment.service';
import { MemberPaymentsService } from '../../../../core/services/member-payments.service';
import { MemberService, type MemberProfile } from '../../../../core/services/member.service';
import { HomeStatusComponent, greetingKeyFor, nextStepOf } from './home-status.component';

const profile = (overrides: Partial<MemberProfile> = {}): MemberProfile => ({
  memberId: 'M-0001',
  status: 'approved',
  fullName: 'কামরুল হাসান',
  fatherOrHusband: 'পিতা',
  mother: 'মাতা',
  dob: '1990-01-01',
  mobile: '01711111111',
  showInNeighbourDirectory: true,
  needsDag: false,
  properties: [],
  nominees: [],
  ...overrides,
});

const notice = (id: string, publishAt: string, body = 'সাধারণ ঘোষণা'): Notice => ({
  id,
  title: `নোটিশ ${id}`,
  body,
  categoryId: null,
  isPublished: true,
  isMembersOnly: false,
  publishAt,
  createdAt: '2026-01-01T00:00:00Z',
  updatedAt: '2026-01-01T00:00:00Z',
});

const event = (id: string, startAt: string): EventItem => ({
  id,
  title: `অনুষ্ঠান ${id}`,
  description: null,
  location: null,
  categoryId: null,
  startAt,
  endAt: null,
  isPublished: true,
  isMembersOnly: false,
  createdAt: '2026-01-01T00:00:00Z',
  updatedAt: '2026-01-01T00:00:00Z',
});

function render(options: { merged?: boolean; idCard?: boolean; error?: boolean } = {}) {
  const getProfile = options.error
    ? vi.fn(() => throwError(() => new Error('x')) as Observable<never>)
    : vi.fn(() => of(profile()));
  const summary = vi.fn(() =>
    of({
      currency: 'BDT',
      totalDue: 1500,
      totalPaid: 3000,
      pendingCount: 1,
      pendingAmount: 500,
      dues: [],
      payableFeeTypes: [],
      accounts: [],
    }),
  );
  const getPayable = vi.fn(() =>
    of({ due: [], pendingInstallmentIds: [], totalDue: 1500, accounts: [], payments: [] }),
  );
  const listNotices = vi.fn(() =>
    of([
      notice('n1', '2026-06-01T00:00:00Z'),
      notice('n2', '2026-07-01T00:00:00Z', '<b>লেটেস্ট</b> খবর'),
    ]),
  );
  const listEvents = vi.fn(() =>
    of([
      event('past', '2020-01-01T00:00:00Z'),
      event('soon', '2999-05-10T15:30:00Z'),
      event('later', '2999-06-10T10:00:00Z'),
    ]),
  );
  TestBed.configureTestingModule({
    imports: [HomeStatusComponent],
    providers: [
      provideRouterForLinks(),
      provideTranslateService(),
      {
        provide: FeatureFlagService,
        useValue: {
          isEnabled: (k: string) => (k === 'pay_merged_page' ? (options.merged ?? false) : false),
        },
      },
      { provide: AuthService, useValue: { hasPermission: () => true } },
      { provide: MemberService, useValue: { getProfile } },
      { provide: MemberPaymentsService, useValue: { summary } },
      { provide: InstallmentPaymentService, useValue: { getPayable } },
      { provide: ContentService, useValue: { listNotices, listEvents } },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(HomeStatusComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return { fixture, el, getProfile, summary, getPayable, listNotices, listEvents };
}

/** The shortcut tiles are plain routerLinks; an empty route table is enough. */
function provideRouterForLinks() {
  return provideRouter([]);
}

describe('greetingKeyFor / nextStepOf', () => {
  it('greets by the time of day', () => {
    expect(greetingKeyFor(6)).toBe('home.greeting.morning');
    expect(greetingKeyFor(13)).toBe('home.greeting.afternoon');
    expect(greetingKeyFor(20)).toBe('home.greeting.evening');
  });

  it('picks the most urgent next step', () => {
    expect(nextStepOf({ status: 'pending', needsDag: false, totalDue: 10 })).toEqual({
      kind: 'pending',
    });
    expect(nextStepOf({ status: 'approved', needsDag: true, totalDue: 10 })).toEqual({
      kind: 'needs_dag',
    });
    expect(nextStepOf({ status: 'approved', needsDag: false, totalDue: 1500 })).toEqual({
      kind: 'dues',
      amount: 1500,
    });
    expect(nextStepOf({ status: 'approved', needsDag: false, totalDue: null })).toEqual({
      kind: 'ok',
    });
    expect(nextStepOf({ status: 'approved', needsDag: false, totalDue: 0 })).toEqual({
      kind: 'ok',
    });
  });
});

describe('HomeStatusComponent', () => {
  it('loads the profile, dues, notices and events cards', () => {
    const { fixture, getProfile, getPayable, listNotices, listEvents } = render();
    expect(getProfile).toHaveBeenCalled();
    expect(getPayable).toHaveBeenCalled();
    expect(listNotices).toHaveBeenCalled();
    expect(listEvents).toHaveBeenCalled();
    expect(fixture.componentRef.instance.profileCard.state()).toBe('ready');
    expect(fixture.componentRef.instance.duesCard.state()).toBe('ready');
    // Latest notice by publish stamp, first upcoming event, dues from the installment endpoint.
    expect(fixture.componentRef.instance.noticeCard.data()?.id).toBe('n2');
    expect(fixture.componentRef.instance.eventCard.data()?.id).toBe('soon');
    expect(fixture.componentRef.instance.duesCard.data()).toEqual({
      due: 1500,
      paid: null,
      verifying: 0,
    });
    expect(fixture.componentRef.instance.payRoute).toBe('/installments');
  });

  it('derives the next step from the profile and the dues', () => {
    const { fixture } = render();
    expect(fixture.componentRef.instance.nextStep()).toEqual({ kind: 'dues', amount: 1500 });
    expect(fixture.componentRef.instance.noticeExcerpt()).toBe('লেটেস্ট খবর'); // markup stripped
  });

  it('stays on the old installments page and adds the plot-map tile with the permission', () => {
    const { fixture, el } = render();
    const ids = fixture.componentRef.instance.shortcuts.map((s) => s.id);
    expect(ids).toContain('plot-map');
    expect(el.textContent).toContain('কামরুল হাসান');
  });

  it('uses the merged payments summary under pay_merged_page', () => {
    const { fixture, getPayable, summary } = render({ merged: true });
    expect(getPayable).not.toHaveBeenCalled();
    expect(summary).toHaveBeenCalled();
    expect(fixture.componentRef.instance.duesCard.data()).toEqual({
      due: 1500,
      paid: 3000,
      verifying: 500,
    });
    expect(fixture.componentRef.instance.payRoute).toBe('/payments');
  });

  it('keeps the profile card in its error state when the profile fails', () => {
    const { fixture } = render({ error: true });
    expect(fixture.componentRef.instance.profileCard.state()).toBe('error');
    expect(fixture.componentRef.instance.nextStep()).toBeNull();
  });
});
