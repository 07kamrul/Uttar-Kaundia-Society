import { TestBed } from '@angular/core/testing';
import { of, Subject, throwError } from 'rxjs';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { describe, expect, it, vi } from 'vitest';
import { AttachmentService } from '../../../../core/services/attachment.service';
import { MemberProfile, MemberService } from '../../../../core/services/member.service';
import { IdCardModalComponent } from './id-card-modal.component';

const profile = {
  memberId: 'UKAMKS-1',
  fullName: 'JANE DOE',
  status: 'approved',
  dob: '1990-01-01',
  mobile: '01712345678',
  nid: '1234567890',
  fatherOrHusband: 'John Doe',
  urgentContactName: 'John',
  urgentContactMobile: '+966501234567',
  receiptNo: '1',
  submissionDate: '2026-01-01',
} as unknown as MemberProfile;

describe('IdCardModalComponent phone display (text only)', () => {
  function setup(lang: 'bn' | 'en') {
    TestBed.configureTestingModule({
      providers: [
        provideTranslateService({ fallbackLang: 'bn' }),
        { provide: MemberService, useValue: { getProfile: () => of(profile) } },
        {
          provide: AttachmentService,
          useValue: { load: () => Promise.reject(new Error('unused')) },
        },
      ],
    });
    TestBed.inject(TranslateService).use(lang);
    const fixture = TestBed.createComponent(IdCardModalComponent);
    fixture.componentRef.setInput('open', true);
    fixture.detectChanges();
    fixture.detectChanges();
    return fixture;
  }

  it('shows the member mobile in international format on both sides of the card', () => {
    const fixture = setup('en');
    const text: string = fixture.nativeElement.textContent;
    expect(text.split('+880 1712 345678').length - 1).toBe(2);
    expect(text).not.toContain('01712345678');
  });

  it('formats the emergency contact number too', () => {
    const fixture = setup('en');
    expect(fixture.nativeElement.textContent).toContain('John · +966 50 123 4567');
  });

  it('uses Bangla digits in bn mode', () => {
    const fixture = setup('bn');
    expect(fixture.nativeElement.textContent).toContain('+৮৮০ ১৭১২ ৩৪৫৬৭৮');
  });

  it('has no call, WhatsApp or copy controls on the card', () => {
    const fixture = setup('en');
    expect(
      fixture.nativeElement.querySelector('a[href^="tel:"], a[href^="https://wa.me"]'),
    ).toBeNull();
    expect(fixture.nativeElement.querySelector('app-phone-link')).toBeNull();
  });

  it('exposes the same text for the exported PNG', () => {
    const fixture = setup('en');
    expect(fixture.componentInstance.phoneText('01712345678')).toBe('+880 1712 345678');
    expect(fixture.componentInstance.phoneText('')).toBe('—');
    expect(fixture.componentInstance.phoneText(undefined)).toBe('—');
  });
});

describe('IdCardModalComponent front/back toggle', () => {
  function setup() {
    TestBed.configureTestingModule({
      providers: [
        provideTranslateService({ fallbackLang: 'bn' }),
        { provide: MemberService, useValue: { getProfile: () => of(profile) } },
        {
          provide: AttachmentService,
          useValue: { load: () => Promise.reject(new Error('unused')) },
        },
      ],
    });
    const fixture = TestBed.createComponent(IdCardModalComponent);
    fixture.componentRef.setInput('open', true);
    fixture.detectChanges();
    fixture.detectChanges();
    return fixture;
  }
  const q = (f: { nativeElement: HTMLElement }, id: string) =>
    f.nativeElement.querySelector(`[data-testid="${id}"]`) as HTMLElement;

  it('starts on the front with the front button pressed', () => {
    const f = setup();
    expect(f.componentInstance.side()).toBe('front');
    expect(q(f, 'idcard-side-front').getAttribute('aria-pressed')).toBe('true');
    expect(q(f, 'idcard-side-back').getAttribute('aria-pressed')).toBe('false');
    expect(q(f, 'idcard-front').classList).toContain('is-current');
    expect(q(f, 'idcard-back').classList).not.toContain('is-current');
  });

  it('shows the back when the back button is pressed and returns with the front button', () => {
    const f = setup();
    q(f, 'idcard-side-back').click();
    f.detectChanges();
    expect(q(f, 'idcard-side-back').getAttribute('aria-pressed')).toBe('true');
    expect(q(f, 'idcard-back').classList).toContain('is-current');
    expect(q(f, 'idcard-cards').classList).toContain('is-back');
    q(f, 'idcard-side-front').click();
    f.detectChanges();
    expect(q(f, 'idcard-front').classList).toContain('is-current');
    expect(q(f, 'idcard-cards').classList).not.toContain('is-back');
  });

  it('flips to the other side when the card itself is tapped', () => {
    const f = setup();
    q(f, 'idcard-front').click();
    f.detectChanges();
    expect(f.componentInstance.side()).toBe('back');
    q(f, 'idcard-back').click();
    f.detectChanges();
    expect(f.componentInstance.side()).toBe('front');
  });

  it('keeps both sides in the page so desktop can show them side by side', () => {
    const f = setup();
    expect(q(f, 'idcard-front')).not.toBeNull();
    expect(q(f, 'idcard-back')).not.toBeNull();
  });
});

describe('IdCardModalComponent open/close behavior', () => {
  /** An Observable that never emits — the profile request stays in flight. */
  function pending(): ReturnType<MemberService['getProfile']> {
    return new Subject<MemberProfile>().asObservable() as ReturnType<MemberService['getProfile']>;
  }

  function make(modules: { getProfile: () => ReturnType<MemberService['getProfile']> }) {
    TestBed.configureTestingModule({
      providers: [
        provideTranslateService({ fallbackLang: 'bn' }),
        { provide: MemberService, useValue: modules },
        {
          provide: AttachmentService,
          useValue: { load: () => Promise.reject(new Error('unused')) },
        },
      ],
    });
    const fixture = TestBed.createComponent(IdCardModalComponent);
    fixture.componentRef.setInput('open', true);
    fixture.detectChanges();
    return fixture;
  }

  it('emits closed on close and on a true backdrop click, not on inner clicks', () => {
    const f = make({ getProfile: () => of(profile) });
    const closed: boolean[] = [];
    f.componentInstance.closed.subscribe(() => closed.push(true));
    f.componentInstance.close();
    expect(closed).toEqual([true]);
    const backdrop = {} as unknown as MouseEvent;
    f.componentInstance.onBackdropClick({
      target: backdrop,
      currentTarget: backdrop,
    } as unknown as MouseEvent);
    expect(closed.length).toBe(2);
    // A click bubbling from inside the card must not close.
    f.componentInstance.onBackdropClick({
      target: f.componentInstance,
      currentTarget: backdrop,
    } as unknown as MouseEvent);
    expect(closed.length).toBe(2);
  });

  it('does not close while a download is in flight', () => {
    const f = make({ getProfile: () => of(profile) });
    const closed: boolean[] = [];
    f.componentInstance.closed.subscribe(() => closed.push(true));
    f.componentInstance.downloading.set(true);
    f.componentInstance.close();
    expect(closed).toEqual([]);
  });

  it('shows the error state and stops retrying when the profile request fails', () => {
    const getProfile = vi.fn(() => throwError(() => new Error('down')));
    const f = make({ getProfile });
    expect(f.componentInstance.loadError()).toBe(true);
    expect(f.componentInstance.loading()).toBe(false);
    // A failed load does not refetch on its own.
    f.componentInstance.load();
    f.componentInstance.load();
    expect(getProfile).toHaveBeenCalledTimes(1);
  });

  it('maps statuses to i18n keys with pending as the fallback', () => {
    const f = make({ getProfile: () => of(profile) });
    const c = f.componentInstance;
    expect(c.statusKey({ ...profile, status: 'approved' })).toBe('idCard.status.approved');
    expect(c.statusKey({ ...profile, status: 'applicant' })).toBe('idCard.status.applicant');
    expect(c.statusKey({ ...profile, status: 'unknown-state' })).toBe('idCard.status.pending');
  });

  it('skips the download entirely without a profile', async () => {
    const f = make({ getProfile: () => pending() });
    await f.componentInstance.download();
    expect(f.componentInstance.downloadError()).toBe(false);
    expect(f.componentInstance.downloading()).toBe(false);
  });

  it('shows a placeholder while the profile is loading', () => {
    const f = make({ getProfile: () => pending() });
    expect(f.componentInstance.loading()).toBe(true);
    expect(f.componentInstance.profile()).toBeNull();
  });
});
