import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { provideHttpClientTesting } from '@angular/common/http/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { Observable, of, throwError } from 'rxjs';
import { vi } from 'vitest';
import {
  MemberService,
  type MemberProfile,
  type MemberProperty,
  type MemberPropertyDoc,
  type MemberPropertyRequest,
} from '../../../../core/services/member.service';
import { AttachmentService } from '../../../../core/services/attachment.service';
import { ProfileComponent } from './profile.component';

const PROFILE = {
  memberId: 'UKAMKS-1',
  status: 'approved',
  fullName: 'Test',
  fatherOrHusband: 'F',
  mother: 'M',
  dob: '2000-01-01',
  mobile: '+8801712345678',
  showInNeighbourDirectory: true,
  properties: [],
  nominees: [],
} as MemberProfile;

function setup(updateProfile = vi.fn((p: object) => of({ ...PROFILE, ...p } as MemberProfile))) {
  TestBed.configureTestingModule({
    imports: [ProfileComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      // Child panels (my documents, data corrections) call the API directly;
      // keep those requests in the test backend instead of the real network.
      provideHttpClient(),
      provideHttpClientTesting(),
      {
        provide: MemberService,
        useValue: {
          getProfile: () => of(PROFILE),
          getPropertyRequests: () => of([]),
          updateProfile,
        },
      },
    ],
  });
  const fixture = TestBed.createComponent(ProfileComponent);
  fixture.detectChanges();
  const toggle = fixture.nativeElement.querySelector(
    '.neighbour-directory-pref input[type="checkbox"]',
  ) as HTMLInputElement;
  return { fixture, toggle, updateProfile };
}

describe('ProfileComponent neighbour-directory preference', () => {
  it('renders the toggle checked from the profile', () => {
    const { toggle } = setup();
    expect(toggle).not.toBeNull();
    expect(toggle.checked).toBe(true);
  });

  it('PATCHes only the boolean and never flags a re-review', () => {
    const { fixture, toggle, updateProfile } = setup();
    toggle.checked = false;
    toggle.dispatchEvent(new Event('change'));
    expect(updateProfile).toHaveBeenCalledWith({ showInNeighbourDirectory: false });
    expect(fixture.componentInstance.profile!.showInNeighbourDirectory).toBe(false);
    expect(fixture.componentInstance.profile!.status).toBe('approved');

    fixture.componentInstance.startEdit();
    expect(fixture.componentInstance.willRequeue).toBe(false);
  });

  it('reverts the toggle when saving fails', () => {
    const { fixture, toggle } = setup(vi.fn(() => throwError(() => new Error('down'))));
    toggle.checked = false;
    toggle.dispatchEvent(new Event('change'));
    expect(toggle.checked).toBe(true);
    expect(fixture.componentInstance.profile!.showInNeighbourDirectory).toBe(true);
    expect(fixture.componentInstance.directoryError).not.toBe('');
  });
});

/* ------------------------------------------------------------------ */
/* Broader component behaviour: load, save, requests, preview, photo.  */
/* ------------------------------------------------------------------ */

const REQUEST: MemberPropertyRequest = {
  id: 7,
  action: 'delete',
  propertyId: 3,
  payload: {
    propertyType: ['আবাসিক'],
    propertyTypeOther: null,
    khatianNo: '101',
    dagNoCs: '5',
    dagNoRs: '9',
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
  createdAt: '2026-03-05T00:00:00Z',
};

const PROPERTY = {
  id: 3,
  propertyType: ['আবাসিক'],
  propertyTypeOther: null,
} as unknown as MemberProperty;

function fullSetup(
  overrides: {
    profile$?: Observable<MemberProfile>;
    requests$?: Observable<MemberPropertyRequest[]>;
    updateProfile?: ReturnType<typeof vi.fn>;
    uploadPhoto?: ReturnType<typeof vi.fn>;
    createPropertyRequest?: ReturnType<typeof vi.fn>;
    withdrawPropertyRequest?: ReturnType<typeof vi.fn>;
  } = {},
) {
  const updateProfile =
    overrides.updateProfile ?? vi.fn((p: object) => of({ ...PROFILE, ...p } as MemberProfile));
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
          getProfile: () => overrides.profile$ ?? of(PROFILE),
          getPropertyRequests: () => overrides.requests$ ?? of([]),
          updateProfile,
          uploadPhoto: overrides.uploadPhoto ?? vi.fn(() => of(PROFILE)),
          createPropertyRequest: overrides.createPropertyRequest ?? vi.fn(() => of(REQUEST)),
          withdrawPropertyRequest: overrides.withdrawPropertyRequest ?? vi.fn(() => of(REQUEST)),
        },
      },
      {
        provide: AttachmentService,
        useValue: {
          load: vi.fn(() => Promise.resolve(new Blob(['x']))),
          download: vi.fn(() => Promise.resolve()),
        },
      },
    ],
  });
  const fixture = TestBed.createComponent(ProfileComponent);
  fixture.detectChanges();
  return { fixture, component: fixture.componentInstance, updateProfile };
}

describe('ProfileComponent loading and status display', () => {
  it('shows the translated error message when the profile fails to load', () => {
    const { fixture, component } = fullSetup({
      profile$: throwError(() => new Error('down')),
    });
    expect(component.error).toBe(
      TestBed.inject(TranslateService).instant('member.profile.loadError'),
    );
    expect(component.loading).toBe(false);
    expect(component.profile).toBeNull();
    expect(component.avatarInitial).toBe('—');
    void fixture;
  });

  it('shows the requests error message when requests fail to load', () => {
    const { component } = fullSetup({ requests$: throwError(() => new Error('down')) });
    expect(component.requestsError).not.toBe('');
    expect(component.requestsLoading).toBe(false);
  });

  it('derives status tone, key and class for approved, rejected and pending', () => {
    const { fixture, component } = fullSetup();
    component.profile = { ...PROFILE, status: 'approved' } as MemberProfile;
    expect(component.statusTone).toBe('approved');
    expect(component.statusKey).toBe('member.profile.statusApproved');
    expect(component.statusClass).toBe('profile-status-badge approved');

    component.profile = { ...PROFILE, status: 'rejected' } as MemberProfile;
    expect(component.statusTone).toBe('rejected');
    expect(component.statusKey).toBe('member.profile.statusRejected');
    expect(component.statusClass).toBe('profile-status-badge rejected');

    component.profile = { ...PROFILE, status: 'other' } as unknown as MemberProfile;
    expect(component.statusTone).toBe('pending');
    expect(component.statusKey).toBe('member.profile.statusPending');
    expect(component.statusClass).toBe('profile-status-badge pending');
    expect(component.avatarInitial).toBe('T');
    void fixture;
  });

  it('falls back to the permanent address line when no current address exists', () => {
    const { component } = fullSetup();
    expect(
      component.hasCurrentAddress({ ...PROFILE, currentHouse: undefined } as MemberProfile),
    ).toBe(false);
    expect(
      component.hasCurrentAddress({ ...PROFILE, currentHouse: 'বাড়ি' } as MemberProfile),
    ).toBe(true);
    expect(component.isImageDataUrl('data:image/png;base64,x')).toBe(true);
    expect(component.isImageDataUrl('/uploads/f.pdf')).toBe(false);
  });

  it('builds a request reference, labels and property summaries', () => {
    const { component } = fullSetup();
    expect(component.referenceFor(REQUEST)).toBe('PR-2026-0007');
    expect(component.requestPropertySummary(REQUEST)).toBe('আবাসিক · Khatian 101 · CS 5 · RS 9');
    expect(component.propertyTypes(PROPERTY as never)).toBe('আবাসিক');
    expect(component.hasPendingRequest(3)).toBe(false);
    component.requests = [REQUEST];
    expect(component.hasPendingRequest(3)).toBe(true);
    expect(component.hasPendingRequest(9)).toBe(false);
  });
});

describe('ProfileComponent edit and save', () => {
  it('blocks the save when the draft mobile is impossible', () => {
    const { component, updateProfile } = fullSetup();
    component.startEdit();
    component.draft = { ...component.draft, mobile: '12345' };
    component.saveProfile();
    expect(component.saveError).not.toBe('');
    expect(component.saving).toBe(false);
    expect(updateProfile).not.toHaveBeenCalled();
  });

  it('uploads the picked photo first and then patches the details', async () => {
    const uploaded = { ...PROFILE, memberPhotoUrl: '/uploads/new.jpg' } as MemberProfile;
    const uploadPhoto = vi.fn(() => of(uploaded));
    const { component, updateProfile } = fullSetup({ uploadPhoto });
    component.startEdit();
    component.selectedPhoto = new File(['x'], 'a.jpg', { type: 'image/jpeg' });
    component.photoPreviewUrl = 'blob:preview';
    component.saveProfile();
    expect(uploadPhoto).toHaveBeenCalled();
    // photo branch success resets the draft photo and patches details
    await vi.waitFor(() => expect(updateProfile).toHaveBeenCalled());
    expect(component.profile).not.toBeNull();
    expect(component.photoFailed()).toBe(false);
    expect(component.selectedPhoto).toBeNull();
    expect(component.editing).toBe(false);
    expect(component.saving).toBe(false);
  });

  it('keeps the draft and reports an error when the photo upload fails', () => {
    const uploadPhoto = vi.fn(() => throwError(() => new Error('up fail')));
    const { component, updateProfile } = fullSetup({ uploadPhoto });
    component.startEdit();
    component.selectedPhoto = new File(['x'], 'a.jpg', { type: 'image/jpeg' });
    component.saveProfile();
    expect(component.photoUploadError).not.toBe('');
    expect(component.saving).toBe(false);
    expect(updateProfile).not.toHaveBeenCalled();
    expect(component.selectedPhoto).not.toBeNull(); // draft preserved for retry
  });

  it('reports an error when the details patch fails', () => {
    const updateProfile = vi.fn(() => throwError(() => new Error('patch fail')));
    const { component } = fullSetup({ updateProfile });
    component.startEdit();
    component.saveProfile();
    expect(component.saveError).not.toBe('');
    expect(component.saving).toBe(false);
    expect(component.editing).toBe(true);
  });

  it('flags a re-review only when a core field changes on an approved profile', () => {
    const { component } = fullSetup();
    component.startEdit();
    expect(component.willRequeue).toBe(false);
    component.draft = { ...component.draft, fullName: 'Changed' };
    component.checkRequeue();
    expect(component.willRequeue).toBe(true);

    component.profile = { ...PROFILE, status: 'pending' } as MemberProfile;
    component.draft = { ...component.draft, fullName: PROFILE.fullName };
    component.checkRequeue();
    expect(component.willRequeue).toBe(false);
  });

  it('cancelling the edit clears the draft and photo selection', () => {
    const { component } = fullSetup();
    component.startEdit();
    component.selectedPhoto = new File(['x'], 'a.png', { type: 'image/png' });
    component.photoPreviewUrl = 'blob:preview';
    component.cancelEdit();
    expect(component.editing).toBe(false);
    expect(component.draft).toEqual({});
    expect(component.selectedPhoto).toBeNull();
    expect(component.photoPreviewUrl).toBeNull();
    expect(component.saveError).toBe('');
  });
});

describe('ProfileComponent photo selection', () => {
  function makeInput(file: File | null): HTMLInputElement {
    const input = document.createElement('input');
    input.type = 'file';
    if (file) {
      Object.defineProperty(input, 'files', { value: [file] });
    }
    return input;
  }

  it('rejects non-jpeg/png files with a message', () => {
    const { component } = fullSetup();
    component.onPhotoSelected({
      target: makeInput(new File(['x'], 'a.gif', { type: 'image/gif' })),
    } as unknown as Event);
    expect(component.photoInputError).not.toBe('');
    expect(component.selectedPhoto).toBeNull();
  });

  it('rejects files over 3 MB with a message', () => {
    const { component } = fullSetup();
    const big = { name: 'a.jpg', type: 'image/jpeg', size: 4 * 1024 * 1024 };
    component.onPhotoSelected({ target: makeInput(big as unknown as File) } as unknown as Event);
    expect(component.photoInputError).not.toBe('');
    expect(component.selectedPhoto).toBeNull();
  });

  it('accepts a small jpeg and clears stale errors', () => {
    const { component } = fullSetup();
    component.photoInputError = 'stale';
    const createObjectUrl = vi.fn(() => 'blob:photo');
    vi.stubGlobal('URL', Object.assign(Object.create(URL), { createObjectURL: createObjectUrl }));
    try {
      component.onPhotoSelected({
        target: makeInput(new File(['x'], 'a.jpg', { type: 'image/jpeg' })),
      } as unknown as Event);
      expect(component.photoInputError).toBe('');
      expect(component.selectedPhoto).not.toBeNull();
      expect(component.photoPreviewUrl).toBe('blob:photo');
    } finally {
      vi.unstubAllGlobals();
    }
  });

  it('ignores a cancelled file picker', () => {
    const { component } = fullSetup();
    component.onPhotoSelected({ target: makeInput(null) } as unknown as Event);
    expect(component.selectedPhoto).toBeNull();
    expect(component.photoInputError).toBe('');
  });
});

describe('ProfileComponent property requests', () => {
  it('submits a delete request and reloads the list on success', async () => {
    const createPropertyRequest = vi.fn(() => of(REQUEST));
    const { component } = fullSetup({ createPropertyRequest, requests$: of([REQUEST]) });
    component.requests = [];
    component.requestDelete(PROPERTY);
    expect(component.showDeleteModal).toBe(true);
    component.confirmDelete();
    await vi.waitFor(() => expect(component.requestSuccess).not.toBe(''));
    expect(createPropertyRequest).toHaveBeenCalled();
    expect(component.showDeleteModal).toBe(false);
    expect(component.deleteSubmitting).toBe(false);
  });

  it('surfaces a backend detail message when the delete request fails', async () => {
    const err = { error: { detail: 'মূল্যায়ন চলছে' } };
    const createPropertyRequest = vi.fn(() => throwError(() => err));
    const { component } = fullSetup({ createPropertyRequest });
    component.requestDelete(PROPERTY);
    component.confirmDelete();
    await vi.waitFor(() => expect(component.requestActionError).toBe('মূল্যায়ন চলছে'));
    expect(component.showDeleteModal).toBe(false);
  });

  it('withdraws a pending request and clears the modal on success', async () => {
    const withdrawPropertyRequest = vi.fn(() => of(REQUEST));
    const { component } = fullSetup({ withdrawPropertyRequest });
    component.requests = [REQUEST];
    component.requestWithdraw(REQUEST);
    expect(component.showWithdrawModal).toBe(true);
    component.confirmWithdraw();
    await vi.waitFor(() => expect(component.requestSuccess).not.toBe(''));
    expect(withdrawPropertyRequest).toHaveBeenCalledWith(7);
    expect(component.showWithdrawModal).toBe(false);
    expect(component.withdrawSubmitting).toBe(false);
  });

  it('reports the translated withdraw failure without a detail message', async () => {
    const withdrawPropertyRequest = vi.fn(() => throwError(() => new Error('down')));
    const { component } = fullSetup({ withdrawPropertyRequest });
    component.requestWithdraw(REQUEST);
    component.confirmWithdraw();
    await vi.waitFor(() => expect(component.requestActionError).not.toBe(''));
    expect(component.showWithdrawModal).toBe(false);
  });

  it('ignores confirm calls with no pending target', () => {
    const createPropertyRequest = vi.fn(() => of(REQUEST));
    const { component } = fullSetup({ createPropertyRequest });
    component.confirmDelete();
    component.confirmWithdraw();
    expect(createPropertyRequest).not.toHaveBeenCalled();
    expect(component.deleteSubmitting).toBe(false);
    expect(component.withdrawSubmitting).toBe(false);
  });

  it('dismisses the success banner', () => {
    const { component } = fullSetup();
    component.requestSuccess = 'ok';
    component.dismissRequestSuccess();
    expect(component.requestSuccess).toBe('');
  });
});

describe('ProfileComponent document preview', () => {
  it('opens image documents directly without fetching a blob', () => {
    const { component } = fullSetup();
    const doc: MemberPropertyDoc = { id: 1, docType: 'নামান্তর', fileUrl: '/uploads/doc.jpg' };
    component.openDocPreview(doc);
    expect(component.previewUrl).toBe('/uploads/doc.jpg');
    expect(component.previewTitle).toBe('নামান্তর');
    expect(component.previewIsImage).toBe(true);
    expect(component.previewLoading).toBe(false);
  });

  it('ignores documents without a file', () => {
    const { component } = fullSetup();
    component.openDocPreview({ id: 1, docType: 'x', fileUrl: undefined });
    expect(component.previewUrl).toBeNull();
  });

  it('fetches non-image documents as a blob and names the download', async () => {
    const { component } = fullSetup();
    const createObjectUrl = vi.fn(() => 'blob:doc');
    vi.stubGlobal('URL', Object.assign(Object.create(URL), { createObjectURL: createObjectUrl }));
    try {
      component.openDocPreview({ id: 2, docType: 'দলিল', fileUrl: '/uploads/doc.pdf' });
      expect(component.previewLoading).toBe(true);
      await vi.waitFor(() => expect(component.previewLoading).toBe(false));
      expect(component.previewUrl).toBe('blob:doc');
      expect(createObjectUrl).toHaveBeenCalled();
      component.closePreview();
      expect(component.previewUrl).toBeNull();
    } finally {
      vi.unstubAllGlobals();
    }
  });

  it('shows the missing-file error when a blob preview cannot load', async () => {
    const load = vi.fn(() => Promise.reject(new Error('404')));
    const { component } = fullSetup();
    vi.spyOn(TestBed.inject(AttachmentService), 'load').mockImplementation(load);
    component.openDocPreview({ id: 2, docType: 'দলিল', fileUrl: '/uploads/doc.pdf' });
    await vi.waitFor(() => expect(component.previewError).not.toBe(''));
    expect(component.previewLoading).toBe(false);
    expect(component.previewUrl).toBeNull();
  });

  it('reports image load failures inside the preview', () => {
    const { component } = fullSetup();
    component.previewUrl = '/uploads/broken.jpg';
    component.onPreviewImageError();
    expect(component.previewError).not.toBe('');
    expect(component.previewUrl).toBeNull();
    // no-op when nothing is open
    component.onPreviewImageError();
    expect(component.previewError).not.toBe('');
  });

  it('downloads the open preview and reports failures', async () => {
    const download = vi.fn(() => Promise.resolve());
    const { component } = fullSetup();
    const attachments = TestBed.inject(AttachmentService);
    vi.spyOn(attachments, 'download').mockImplementation(download);
    component.openDocPreview({ id: 2, docType: 'দলিল', fileUrl: '/uploads/doc.pdf' });
    component.downloadPreview();
    await vi.waitFor(() => expect(download).toHaveBeenCalled());
    expect(component.downloadError).toBe('');

    const failing = vi.fn(() => Promise.reject(new Error('no net')));
    vi.spyOn(attachments, 'download').mockImplementation(failing);
    component.downloadPreview();
    await vi.waitFor(() => expect(component.downloadError).not.toBe(''));
  });

  it('skips the download when no preview is open', () => {
    const { component } = fullSetup();
    component.downloadPreview();
    expect(component.downloadError).toBe('');
  });

  it('refuses to embed previews from unsafe URLs', () => {
    const { component } = fullSetup();
    component.previewUrl = 'javascript:alert(1)';
    expect(component.previewFrameUrl).toBeNull();
  });
});
