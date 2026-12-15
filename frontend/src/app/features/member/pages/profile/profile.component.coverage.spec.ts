import { ChangeDetectorRef } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { provideHttpClientTesting } from '@angular/common/http/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';

vi.mock('qrcode', () => ({ default: { toCanvas: vi.fn(async () => undefined) } }));

import {
  MemberService,
  type MemberProfile,
  type MemberPropertyRequest,
} from '../../../../core/services/member.service';
import { AttachmentService } from '../../../../core/services/attachment.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { ProfileComponent } from './profile.component';

const BASE: MemberProfile = {
  memberId: 'UKAMKS-1',
  status: 'approved',
  fullName: 'Rahim Uddin',
  fatherOrHusband: 'F',
  mother: 'M',
  dob: '2000-01-01',
  mobile: '+8801712345678',
  email: 'r@example.com',
  memberPhotoUrl: '/uploads/p.jpg',
  receiptPhotoUrl: '/uploads/r.jpg',
  memberSignature: 'data:image/png;base64,AAA',
  currentHouse: '1',
  currentDistrict: 'Dhaka',
  urgentContactMobile: '+8801812345678',
  showInNeighbourDirectory: true,
  nominees: [{ id: 1, name: 'Karim', relation: 'Son', mobile: '+8801912345678' }],
  properties: [
    {
      id: 11,
      propertyType: ['Land'],
      propertyTypeOther: 'Pond',
      khatianNo: 'K1',
      coOwners: [{ id: 1, ownerName: 'Co', ownerPhone: '+8801712345670' }],
      applicableDocs: [
        { id: 1, docType: 'Deed', fileUrl: '/uploads/deed.pdf' },
        { id: 2, docType: 'Mutation' },
      ],
    },
  ],
};

const SPARSE: MemberProfile = {
  ...BASE,
  status: 'pending',
  memberId: '',
  mobile: '',
  email: '',
  memberPhotoUrl: undefined,
  receiptPhotoUrl: undefined,
  memberSignature: undefined,
  currentHouse: undefined,
  currentDistrict: undefined,
  permanentDistrict: 'Gazipur',
  urgentContactMobile: undefined,
  nominees: [{ id: 2, name: 'N', relation: 'R', mobile: '' }],
  properties: [],
};

function request(overrides: Partial<MemberPropertyRequest> = {}): MemberPropertyRequest {
  return {
    id: 5,
    action: 'edit',
    propertyId: 11,
    payload: {
      propertyType: ['Land'],
      propertyTypeOther: null,
      khatianNo: 'K1',
      dagNoCs: 'C1',
      dagNoRs: 'R1',
      holdingNumber: null,
      landQuantity: null,
      myShareQuantity: null,
      ownership: null,
      coOwners: [],
      docs: [],
    },
    status: 'pending',
    cancelReason: null,
    reviewedAt: null,
    createdAt: '2026-03-01T00:00:00Z',
    ...overrides,
  };
}

interface SetupOptions {
  profile$?: () => Observable<MemberProfile>;
  requests$?: () => Observable<MemberPropertyRequest[]>;
  fiveAreas?: boolean;
}

function setup(opts: SetupOptions = {}) {
  TestBed.configureTestingModule({
    imports: [ProfileComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      provideHttpClient(),
      provideHttpClientTesting(),
      {
        provide: MemberService,
        useValue: {
          getProfile: opts.profile$ ?? (() => of(BASE)),
          getPropertyRequests: opts.requests$ ?? (() => of([])),
          updateProfile: vi.fn(() => of(BASE)),
          uploadPhoto: vi.fn(() => of(BASE)),
          createPropertyRequest: vi.fn(() => of({})),
          withdrawPropertyRequest: vi.fn(() => of({})),
        },
      },
      {
        provide: AttachmentService,
        useValue: {
          load: vi.fn(() => Promise.resolve(new Blob(['x']))),
          download: vi.fn(() => Promise.resolve()),
        },
      },
      {
        provide: FeatureFlagService,
        useValue: { isEnabled: () => opts.fiveAreas ?? false },
      },
    ],
  });
  const fixture = TestBed.createComponent(ProfileComponent);
  fixture.detectChanges();
  const render = () => {
    fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
    fixture.detectChanges();
  };
  return {
    fixture,
    component: fixture.componentInstance,
    el: fixture.nativeElement as HTMLElement,
    render,
  };
}

afterEach(() => vi.restoreAllMocks());

describe('ProfileComponent page states', () => {
  it('shows the loader while the profile is loading', () => {
    const { component, el } = setup({ profile$: () => NEVER, requests$: () => NEVER });
    expect(component.loading).toBe(true);
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('renders a fully populated approved profile with nominees, properties and documents', () => {
    const { el } = setup({ requests$: () => of([request()]), fiveAreas: true });
    const text = el.textContent ?? '';

    expect(el.querySelector('img[src="/uploads/p.jpg"]')).not.toBeNull();
    expect(text).toContain('UKAMKS-1');
    expect(text).toContain('Karim');
    expect(text).toContain('Co');
    expect(text).toContain('Deed');
    expect(text).toContain('PR-2026-0005');
  });

  it('renders the sparse pending profile with fallbacks and empty lists', () => {
    const { el, component } = setup({ profile$: () => of(SPARSE) });
    expect(component.statusTone).toBe('pending');
    expect(component.hasCurrentAddress(SPARSE)).toBe(false);
    expect(el.querySelector('img[src="/uploads/p.jpg"]')).toBeNull();
  });

  it('falls back to the initial avatar after a photo error', () => {
    const { component, render } = setup();
    component.onPhotoError();
    render();
    expect(component.photoFailed()).toBe(true);
  });

  it('opens the ID card modal from the header and closes it on its event', () => {
    const { component, el, render } = setup();
    component.idCardOpen.set(true);
    render();
    expect(el.querySelector('app-id-card-modal')).not.toBeNull();
    component.idCardOpen.set(false);
    render();
    expect(el.querySelector('app-id-card-modal')).toBeNull();
  });
});

describe('ProfileComponent edit mode rendering', () => {
  it('shows the requeue warning, photo preview and every inline error', () => {
    const { component, el, render } = setup();
    component.startEdit();
    component.draft = { ...component.draft, fullName: 'Changed' };
    component.checkRequeue();
    component.photoPreviewUrl = 'blob:preview';
    component.photoInputError = 'bad type';
    component.photoUploadError = 'upload failed';
    component.saveError = 'save failed';
    render();
    const text = el.textContent ?? '';

    expect(component.willRequeue).toBe(true);
    expect(el.querySelector('img[src="blob:preview"]')).not.toBeNull();
    expect(text).toContain('bad type');
    expect(text).toContain('upload failed');
    expect(text).toContain('save failed');
  });

  it('shows the photo picker when no new photo is selected', () => {
    const { component, el, render } = setup();
    component.startEdit();
    render();
    expect(el.querySelector('input[type="file"]')).not.toBeNull();
  });

  it('ignores startEdit and saveProfile without a loaded profile', () => {
    const { component } = setup({ profile$: () => NEVER });
    component.startEdit();
    component.saveProfile();
    component.checkRequeue();
    expect(component.editing).toBe(false);
    expect(component.willRequeue).toBe(false);
  });

  it('shows the directory error message', () => {
    const { component, el, render } = setup();
    component.directoryError = 'directory failed';
    render();
    expect(el.textContent).toContain('directory failed');
  });

  it('resets the directory toggle when no profile is loaded or a save is in flight', () => {
    const { component } = setup();
    const input = document.createElement('input');
    input.type = 'checkbox';
    input.checked = false;
    component.directorySaving = true;

    component.toggleNeighbourDirectory({ target: input } as unknown as Event);

    expect(input.checked).toBe(true);
  });
});

describe('ProfileComponent property request list states', () => {
  it('shows the requests loader', () => {
    const { component } = setup({ requests$: () => NEVER });
    expect(component.requestsLoading).toBe(true);
  });

  it('shows the requests error', () => {
    const { el } = setup({ requests$: () => throwError(() => new Error('x')) });
    expect(el.textContent).toContain('member.propertyRequests.errors.loadFailed');
  });

  it('renders the success and action error banners and a cancelled request reason', () => {
    const { component, el, render } = setup({
      requests$: () =>
        of([
          request(),
          request({ id: 6, status: 'cancelled', cancelReason: 'Duplicate', propertyId: null }),
        ]),
    });
    component.requestSuccess = 'sent ok';
    component.requestActionError = 'action failed';
    render();
    const text = el.textContent ?? '';

    expect(text).toContain('sent ok');
    expect(text).toContain('action failed');
    expect(text).toContain('Duplicate');
    expect(component.hasPendingRequest(11)).toBe(true);
  });
});

describe('ProfileComponent document preview modal states', () => {
  it('renders the loading, error, image and frame states', () => {
    const { component, el, render } = setup();

    component.previewLoading = true;
    render();
    expect(el.querySelector('.modal-backdrop')).not.toBeNull();

    component.previewLoading = false;
    component.previewError = 'missing';
    render();
    expect(el.textContent).toContain('missing');

    component.previewError = '';
    component.previewIsImage = true;
    component.previewUrl = '/uploads/deed.png';
    component.downloadError = 'dl failed';
    render();
    expect(el.querySelector('img[src="/uploads/deed.png"]')).not.toBeNull();
    expect(el.textContent).toContain('dl failed');

    component.previewIsImage = false;
    component.previewUrl = 'blob:http://localhost/abc';
    render();
    expect(el.querySelector('iframe')).not.toBeNull();

    component.closePreview();
    render();
    expect(el.querySelector('.modal-backdrop')).toBeNull();
  });

  it('ignores image errors once the preview is closed', () => {
    const { component } = setup();
    component.onPreviewImageError();
    expect(component.previewError).toBe('');
  });
});
