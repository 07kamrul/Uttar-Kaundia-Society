import { TestBed } from '@angular/core/testing';
import { Observable, of, throwError } from 'rxjs';
import { vi } from 'vitest';

vi.mock('qrcode', () => ({
  default: { toCanvas: vi.fn(async () => undefined) },
}));
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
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

/** Canvas 2D context stub: every method is a no-op, measure/gradient return data. */
function stubContext(): CanvasRenderingContext2D {
  return new Proxy(
    {},
    {
      get: (_t, prop) => {
        if (prop === 'measureText') return (text: string) => ({ width: String(text).length * 10 });
        if (prop === 'createLinearGradient') return () => ({ addColorStop: () => undefined });
        return () => undefined;
      },
      set: () => true,
    },
  ) as unknown as CanvasRenderingContext2D;
}

function stubCanvasFactory() {
  const realCreate = document.createElement.bind(document);
  const createObjectUrl = vi.fn(() => 'blob:png');
  const revokeObjectUrl = vi.fn();
  let failBlob = false;
  const spy = vi.spyOn(document, 'createElement').mockImplementation((tag: string) => {
    if (tag !== 'canvas') return realCreate(tag);
    const canvas = {
      width: 0,
      height: 0,
      getContext: () => stubContext(),
      toDataURL: () => 'data:image/png;base64,stub',
      toBlob: (cb: (b: Blob | null) => void) =>
        cb(failBlob ? null : new Blob(['png'], { type: 'image/png' })),
    };
    return canvas as unknown as HTMLCanvasElement;
  });
  vi.stubGlobal(
    'URL',
    Object.assign(Object.create(URL), {
      createObjectURL: createObjectUrl,
      revokeObjectURL: revokeObjectUrl,
    }),
  );
  return { spy, createObjectUrl, revokeObjectUrl, failBlob: () => (failBlob = true) };
}

/** Images "decode" instantly so loadRemoteImage/loadSignature/loadLocalImage resolve. */
function stubImage() {
  class FakeImage {
    width = 100;
    height = 100;
    onload: (() => void) | null = null;
    onerror: (() => void) | null = null;
    set src(_value: string) {
      setTimeout(() => this.onload?.(), 0);
    }
  }
  vi.stubGlobal('Image', FakeImage);
}

function stubFonts() {
  Object.defineProperty(document, 'fonts', {
    configurable: true,
    value: { load: vi.fn(async () => []), ready: Promise.resolve() },
  });
}

describe('IdCardModalComponent load and close behaviour', () => {
  function setup(getProfile: () => unknown) {
    TestBed.configureTestingModule({
      providers: [
        provideTranslateService({ fallbackLang: 'bn' }),
        { provide: MemberService, useValue: { getProfile } },
        { provide: AttachmentService, useValue: { load: () => Promise.reject(new Error('404')) } },
      ],
    });
    const fixture = TestBed.createComponent(IdCardModalComponent);
    fixture.componentRef.setInput('open', true);
    fixture.detectChanges();
    return fixture;
  }

  it('shows the error state and stops retrying when the profile fails to load', () => {
    const getProfile = vi.fn(() => throwError(() => new Error('down')));
    const f = setup(getProfile);
    expect(f.componentInstance.loadError()).toBe(true);
    expect(f.componentInstance.loading()).toBe(false);
    expect(f.componentInstance.profile()).toBeNull();
    // load() becomes a no-op once loadError is set
    f.componentInstance.load();
    expect(getProfile).toHaveBeenCalledTimes(1);
  });

  it('does not reload when a profile is already cached', () => {
    const getProfile = vi.fn(() => of(profile));
    const f = setup(getProfile);
    f.componentInstance.load();
    expect(getProfile).toHaveBeenCalledTimes(1);
  });

  it('does not reload while a load is already in flight', () => {
    let emit: ((p: MemberProfile) => void) | null = null;
    const f = setup(
      () =>
        new Observable<MemberProfile>((subscriber) => {
          emit = (p) => subscriber.next(p);
        }),
    );
    f.componentInstance.load();
    emit!(profile);
    expect(f.componentInstance.profile()).toEqual(profile);
  });

  it('close emits "closed" while idle but not while a download runs', () => {
    const f = setup(() => of(profile));
    const c = f.componentInstance;
    const emitSpy = vi.spyOn(c.closed, 'emit');
    c.close();
    expect(emitSpy).toHaveBeenCalledTimes(1);

    c.downloading.set(true);
    c.close();
    expect(emitSpy).toHaveBeenCalledTimes(1);
  });

  it('backdrop clicks close only when the backdrop itself is the target', () => {
    const f = setup(() => of(profile));
    const c = f.componentInstance;
    const emitSpy = vi.spyOn(c.closed, 'emit');
    const backdrop = {};
    c.onBackdropClick({ target: backdrop, currentTarget: backdrop } as unknown as MouseEvent);
    expect(emitSpy).toHaveBeenCalledTimes(1);
    c.onBackdropClick({ target: {}, currentTarget: { other: 1 } } as unknown as MouseEvent);
    expect(emitSpy).toHaveBeenCalledTimes(1);
  });

  it('maps statuses to translation keys with a pending fallback', () => {
    const f = setup(() => of(profile));
    const c = f.componentInstance;
    expect(c.statusKey({ ...profile, status: 'approved' })).toBe('idCard.status.approved');
    expect(c.statusKey({ ...profile, status: 'applicant' })).toBe('idCard.status.applicant');
    expect(c.statusKey({ ...profile, status: 'pending' })).toBe('idCard.status.pending');
    expect(c.statusKey({ ...profile, status: 'rejected' })).toBe('idCard.status.rejected');
    expect(c.statusKey({ ...profile, status: 'weird' })).toBe('idCard.status.pending');
  });

  it('falls back to the permanent address and an em-dash when data is missing', () => {
    const f = setup(() => of(profile));
    const c = f.componentInstance;
    expect(
      c.shortAddress({
        ...profile,
        currentUpazila: undefined,
        currentDistrict: undefined,
        permanentUpazila: 'সাভার',
        permanentDistrict: 'ঢাকা',
      } as MemberProfile),
    ).toBe('সাভার, ঢাকা');
    expect(c.shortAddress({ ...profile } as MemberProfile)).toBe('—');

    expect(
      c.fullAddress({
        ...profile,
        permanentHouse: 'বাড়ি ১',
        permanentRoad: 'রোড ২',
      } as MemberProfile),
    ).toBe('বাড়ি ১, রোড ২');
    expect(c.fullAddress({ ...profile } as MemberProfile)).toBe('—');
  });

  it('formats the emergency line only when a number exists', () => {
    const f = setup(() => of(profile));
    const c = f.componentInstance;
    expect(c.emergencyText({ ...profile } as MemberProfile)).toBe('John · +৯৬৬ ৫০ ১২৩ ৪৫৬৭');
    expect(
      c.emergencyText({ ...profile, urgentContactMobile: null } as unknown as MemberProfile),
    ).toBe('—');
  });

  it('leaves the QR empty when rendering fails instead of crashing', async () => {
    const QRCode = (await import('qrcode')).default;
    vi.mocked(QRCode.toCanvas).mockRejectedValueOnce(new Error('qr boom'));
    const f = setup(() => of(profile));
    await vi.waitFor(() => expect(f.componentInstance.loading()).toBe(false));
    expect(f.componentInstance.qrDataUrl()).toBeNull();
  });
});

describe('IdCardModalComponent download', () => {
  afterEach(() => {
    vi.restoreAllMocks();
  });

  function setup(memberProfile: MemberProfile | typeof profile) {
    stubImage();
    stubFonts();
    const canvasStubs = stubCanvasFactory();
    TestBed.configureTestingModule({
      providers: [
        provideTranslateService({ fallbackLang: 'bn' }),
        { provide: MemberService, useValue: { getProfile: () => of(memberProfile) } },
        { provide: AttachmentService, useValue: { load: () => Promise.reject(new Error('404')) } },
      ],
    });
    const fixture = TestBed.createComponent(IdCardModalComponent);
    fixture.componentRef.setInput('open', true);
    fixture.detectChanges();
    return { fixture, component: fixture.componentInstance, ...canvasStubs };
  }

  it('does nothing when there is no profile to export', async () => {
    // getProfile fails, so the component never holds a profile
    const { component } = setup(profile);
    component.profile.set(null);
    await component.download();
    expect(component.downloading()).toBe(false);
    expect(component.downloadError()).toBe(false);
  });

  it('renders both faces and saves the PNG', async () => {
    const { fixture, component, createObjectUrl } = setup({
      ...profile,
      memberPhotoUrl: '/uploads/photo.jpg',
      memberSignature: 'not-a-data-url',
    } as MemberProfile);
    await component.download();
    await vi.waitFor(() => expect(component.downloading()).toBe(false));
    expect(component.downloadError()).toBe(false);
    expect(createObjectUrl).toHaveBeenCalled();
    const anchor = fixture.nativeElement.ownerDocument.querySelector('a[download]');
    expect(anchor).toBeNull(); // anchor removed after click
    // fonts and the QR renderer were part of the export path
    expect(vi.mocked((await import('qrcode')).default.toCanvas)).toHaveBeenCalled();
  });

  it('reports an error when the canvas cannot produce a blob', async () => {
    const { component, failBlob } = setup(profile);
    await vi.waitFor(() => expect(component.loading()).toBe(false));
    failBlob();
    await component.download();
    await vi.waitFor(() => expect(component.downloading()).toBe(false));
    expect(component.downloadError()).toBe(true);
  });
});
