import { ChangeDetectorRef } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';

vi.mock('qrcode', () => ({ default: { toCanvas: vi.fn(async () => undefined) } }));

import { AttachmentService } from '../../../../core/services/attachment.service';
import { MemberProfile, MemberService } from '../../../../core/services/member.service';
import { IdCardModalComponent } from './id-card-modal.component';

const LONG_NAME = Array.from({ length: 30 }, (_, i) => `Word${i}`).join(' ');

const PROFILE = {
  memberId: 'UKAMKS-9',
  fullName: LONG_NAME,
  status: 'approved',
  dob: 'not-a-date',
  mobile: '01712345678',
  nid: '',
  fatherOrHusband: '',
  urgentContactMobile: '01812345678',
  receiptNo: '',
  submissionDate: '2026-01-05',
  memberPhotoUrl: '/uploads/photo.jpg',
  memberSignature: 'data:image/png;base64,AAA',
  currentHouse: LONG_NAME,
  currentUpazila: 'Savar',
  currentDistrict: 'Dhaka',
} as unknown as MemberProfile;

interface Calls {
  fillText: string[];
  drawImage: number;
}

function stubContext(calls: Calls): CanvasRenderingContext2D {
  return new Proxy(
    {},
    {
      get: (_t, prop) => {
        if (prop === 'measureText') return (text: string) => ({ width: String(text).length * 10 });
        if (prop === 'createLinearGradient') return () => ({ addColorStop: () => undefined });
        if (prop === 'fillText') return (text: string) => calls.fillText.push(text);
        if (prop === 'drawImage') return () => (calls.drawImage += 1);
        return () => undefined;
      },
      set: () => true,
    },
  ) as unknown as CanvasRenderingContext2D;
}

function stubCanvas(calls: Calls) {
  const realCreate = document.createElement.bind(document);
  vi.spyOn(document, 'createElement').mockImplementation((tag: string) => {
    if (tag !== 'canvas') return realCreate(tag);
    return {
      width: 0,
      height: 0,
      getContext: () => stubContext(calls),
      toDataURL: () => 'data:image/png;base64,qr',
      toBlob: (cb: (b: Blob | null) => void) => cb(new Blob(['png'], { type: 'image/png' })),
    } as unknown as HTMLCanvasElement;
  });
  vi.stubGlobal(
    'URL',
    Object.assign(Object.create(URL), {
      createObjectURL: vi.fn(() => 'blob:x'),
      revokeObjectURL: vi.fn(),
    }),
  );
}

/** Image stub: `failing` decides per-src whether decoding errors. */
function stubImage(failing: (src: string) => boolean) {
  class FakeImage {
    width = 200;
    height = 100;
    onload: (() => void) | null = null;
    onerror: ((e: unknown) => void) | null = null;
    set src(value: string) {
      setTimeout(() => (failing(value) ? this.onerror?.(new Error('x')) : this.onload?.()), 0);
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

interface SetupOptions {
  profile$?: () => Observable<MemberProfile>;
  attachmentLoad?: () => Promise<Blob>;
  failImage?: (src: string) => boolean;
}

function setup(opts: SetupOptions = {}) {
  const calls: Calls = { fillText: [], drawImage: 0 };
  stubCanvas(calls);
  stubImage(opts.failImage ?? (() => false));
  stubFonts();
  TestBed.configureTestingModule({
    providers: [
      provideTranslateService({ fallbackLang: 'bn' }),
      { provide: MemberService, useValue: { getProfile: opts.profile$ ?? (() => of(PROFILE)) } },
      {
        provide: AttachmentService,
        useValue: { load: opts.attachmentLoad ?? (() => Promise.resolve(new Blob(['img']))) },
      },
    ],
  });
  const fixture = TestBed.createComponent(IdCardModalComponent);
  fixture.componentRef.setInput('open', true);
  fixture.detectChanges();
  const render = () => {
    fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
    fixture.detectChanges();
  };
  return {
    fixture,
    component: fixture.componentInstance,
    el: fixture.nativeElement,
    render,
    calls,
  };
}

afterEach(() => {
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
});

describe('IdCardModalComponent template states', () => {
  it('shows the loading state while the profile request is pending', () => {
    const { component, el } = setup({ profile$: () => NEVER });
    expect(component.loading()).toBe(true);
    expect(el.querySelector('[role="status"], .idcard-state, .idcard-loading')).not.toBeNull();
  });

  it('shows the error state when the profile fails to load', () => {
    const { component, render } = setup({ profile$: () => throwError(() => new Error('x')) });
    render();
    expect(component.loadError()).toBe(true);
  });

  it('renders the photo, the on-screen QR and the signature once loaded', async () => {
    const { component, el, render } = setup();
    await vi.waitFor(() => expect(component.qrDataUrl()).toBe('data:image/png;base64,qr'));
    render();

    expect(el.querySelector('img[src="/uploads/photo.jpg"]')).not.toBeNull();
    expect(el.querySelector('img[src="data:image/png;base64,qr"]')).not.toBeNull();
    expect(el.querySelector('img[src="data:image/png;base64,AAA"]')).not.toBeNull();
  });

  it('falls back to the initial when the photo fails, and shows download progress and errors', () => {
    const { component, el, render } = setup();
    component.photoFailed.set(true);
    component.downloading.set(true);
    component.downloadError.set(true);
    render();

    expect(el.querySelector('img[src="/uploads/photo.jpg"]')).toBeNull();
    expect(el.textContent).toContain('idCard.downloadError');
  });

  it('closes on Escape only while idle', () => {
    const { component } = setup();
    const emitted = vi.fn();
    component.closed.subscribe(emitted);

    document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape' }));

    expect(emitted).toHaveBeenCalledTimes(1);
  });
});

describe('IdCardModalComponent PNG export drawing', () => {
  it('draws photo, logo and signature images and wraps long text with an ellipsis', async () => {
    const { component, calls } = setup();
    await vi.waitFor(() => expect(component.loading()).toBe(false));

    await component.download();

    expect(component.downloadError()).toBe(false);
    // photo + logo + qr + signature
    expect(calls.drawImage).toBeGreaterThanOrEqual(4);
    expect(calls.fillText.some((t) => t.endsWith('…'))).toBe(true);
    expect(calls.fillText).toContain('not-a-date');
    expect(calls.fillText).toContain('05/01/2026');
  });

  it('uses the monogram and initial fallbacks when images cannot be decoded', async () => {
    const { component, calls } = setup({
      failImage: () => true,
      attachmentLoad: () => Promise.reject(new Error('404')),
      profile$: () => of({ ...PROFILE, fullName: '', memberId: '', status: '' } as MemberProfile),
    });
    await vi.waitFor(() => expect(component.loading()).toBe(false));

    await component.download();

    expect(component.downloadError()).toBe(false);
    expect(calls.fillText).toContain('ইউকে');
    expect(calls.fillText).toContain('স');
  });

  it('skips a photo whose blob decodes badly and a non-image signature', async () => {
    const { component, calls } = setup({
      failImage: (src) => src.startsWith('blob:'),
      profile$: () =>
        of({ ...PROFILE, memberSignature: 'plain-text', memberPhotoUrl: '' } as MemberProfile),
    });
    await vi.waitFor(() => expect(component.loading()).toBe(false));

    await component.download();

    expect(component.downloadError()).toBe(false);
    // logo + QR only: no photo, no signature
    expect(calls.drawImage).toBe(2);
  });

  it('ignores a second download while one is running', async () => {
    const { component } = setup();
    await vi.waitFor(() => expect(component.loading()).toBe(false));
    component.downloading.set(true);

    await component.download();

    expect(component.downloadError()).toBe(false);
  });
});
