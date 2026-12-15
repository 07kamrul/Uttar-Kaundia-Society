import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { ChangeDetectorRef } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormBuilder } from '@angular/forms';
import { provideRouter, Router } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import bn from '../../../../public/i18n/bn.json';
import { FeatureFlagKey, FeatureFlagService } from '../../core/services/feature-flag.service';
import type { PaymentAccount } from '../../core/models/registration.model';
import {
  isDuplicateSubmissionError,
  RegistrationPageComponent,
} from './registration-page.component';
import { RegistrationDraftService } from './services/registration-draft.service';
import {
  applicableDocsArray,
  buildApplicableDocGroup,
  buildNomineeGroup,
  buildPropertyGroup,
  propertiesArray,
} from './registration-form.builder';

const DATA_URL = 'data:image/jpeg;base64,AAAA';

class MemoryStorage {
  private readonly entries = new Map<string, string>();
  get length(): number {
    return this.entries.size;
  }
  clear(): void {
    this.entries.clear();
  }
  getItem(key: string): string | null {
    return this.entries.get(key) ?? null;
  }
  key(index: number): string | null {
    return [...this.entries.keys()][index] ?? null;
  }
  removeItem(key: string): void {
    this.entries.delete(key);
  }
  setItem(key: string, value: string): void {
    this.entries.set(key, String(value));
  }
}

const ADDRESS = {
  division: 'ঢাকা',
  district: 'ঢাকা',
  upazila: 'সাভার',
  postOffice: 'সাভার',
  road: 'মেইন রোড',
  house: '১২',
};

describe('RegistrationPageComponent (coverage)', () => {
  let http: HttpTestingController;
  let translate: TranslateService;
  const fb = new FormBuilder();

  function configure(flags: FeatureFlagKey[]): void {
    const enabled = new Set(flags);
    TestBed.configureTestingModule({
      providers: [
        provideHttpClient(),
        provideHttpClientTesting(),
        provideRouter([]),
        provideTranslateService(),
        {
          provide: FeatureFlagService,
          useValue: { isEnabled: (k: FeatureFlagKey) => enabled.has(k) },
        },
      ],
    });
    http = TestBed.inject(HttpTestingController);
    translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
  }

  function mount(): ComponentFixture<RegistrationPageComponent> {
    const fixture = TestBed.createComponent(RegistrationPageComponent);
    fixture.detectChanges();
    return fixture;
  }

  function create(...flags: FeatureFlagKey[]): ComponentFixture<RegistrationPageComponent> {
    configure(flags);
    return mount();
  }

  function flushInitial(fee: object | null = { admission_fee: 500 }): void {
    http
      .match(() => true)
      .forEach((r) => {
        if (r.cancelled) return;
        if (r.request.url.endsWith('/public/fee-settings')) r.flush(fee);
        else if (r.request.url.endsWith('/public/registration-config'))
          r.flush({ consent_version: '2026-10', payment_accounts: [] });
        else if (r.request.url.endsWith('bd-geo.json'))
          r.flush({ divisions: [], districts: [], upazilas: [] });
        else r.flush([]);
      });
  }

  /** Re-renders an OnPush host after direct state changes. */
  function render(fixture: ComponentFixture<RegistrationPageComponent>): HTMLElement {
    fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
    fixture.detectChanges();
    return fixture.nativeElement as HTMLElement;
  }

  const t = (key: string, params?: Record<string, unknown>) => translate.instant(key, params);

  function fillMember(page: RegistrationPageComponent): void {
    page.form.patchValue({
      fullName: 'রহিম',
      fatherOrHusband: 'করিম',
      mother: 'রহিমা',
      dob: '1990-02-03',
      gender: 'পুরুষ',
      mobile: '+8801711111111',
      email: 'rahim@example.com',
      nid: '1234567890',
      memberPhoto: DATA_URL,
    });
    for (const name of ['currentAddress', 'permanentAddress']) {
      const group = page.form.get(name)!;
      for (const [field, value] of Object.entries(ADDRESS)) group.get(field)!.setValue(value);
    }
  }

  function addProperty(
    page: RegistrationPageComponent,
    over: Record<string, unknown> = {},
    withFile = true,
  ) {
    const group = buildPropertyGroup(fb);
    group.patchValue({
      propertyType: ['জমি'],
      khatianNo: '২২১৪',
      dagNo: { cs: '৩৪৫', rs: '৪৫৬' },
      landQuantity: '2.5',
      myShareQuantity: '1.25',
      ownership: 'একক',
      ...over,
    });
    const docs = applicableDocsArray(group);
    docs.push(buildApplicableDocGroup(fb, 'খতিয়ান/পর্চা'));
    if (withFile) docs.at(0).patchValue({ fileName: 'a.jpg', fileDataUrl: DATA_URL });
    propertiesArray(page.form).push(group);
    page.form.patchValue({ propertyCount: propertiesArray(page.form).length });
    return group;
  }

  function fillRest(page: RegistrationPageComponent): void {
    page.form.patchValue({
      urgentContactName: 'করিম',
      urgentContactMobile: '+8801811111111',
      admissionFee: 500,
      subscription: 60,
      paymentMethod: 'bkash',
      receiptNo: 'T123',
      declarationAccepted: true,
    });
    page.nominees.at(0).patchValue({ name: 'রহিমা', mobile: '+8801911111111' });
  }

  function fillAll(page: RegistrationPageComponent): void {
    fillMember(page);
    addProperty(page);
    fillRest(page);
  }

  function account(method: string): PaymentAccount {
    return {
      id: 7,
      type: 'mfs',
      method,
      displayOrder: 1,
      label: 'bKash',
      bankName: null,
      branchName: null,
      accountName: null,
      accountNumber: '01700000000',
    } as PaymentAccount;
  }

  beforeEach(() => {
    TestBed.resetTestingModule();
    Object.defineProperty(globalThis, 'localStorage', {
      value: new MemoryStorage(),
      configurable: true,
      writable: true,
    });
    vi.spyOn(window, 'scrollTo').mockImplementation(() => undefined);
  });

  afterEach(() => vi.restoreAllMocks());

  describe('isDuplicateSubmissionError', () => {
    it('recognises only the three duplicate codes', () => {
      expect(isDuplicateSubmissionError({ code: 'APPLICATION_PENDING' })).toBe(true);
      expect(isDuplicateSubmissionError({ code: 'ALREADY_REGISTERED' })).toBe(true);
      expect(isDuplicateSubmissionError({ code: 'OTHER' })).toBe(false);
      expect(isDuplicateSubmissionError(null)).toBe(false);
      expect(isDuplicateSubmissionError('x')).toBe(false);
    });
  });

  describe('rendering every step', () => {
    it.each([[[] as FeatureFlagKey[]], [['reg_simplified_ui'] as FeatureFlagKey[]]])(
      'renders steps 1 to 6 with flags %j',
      (flags) => {
        // Arrange
        const fixture = create(...flags);
        flushInitial();
        const page = fixture.componentInstance;
        fillAll(page);

        // Act / Assert
        for (let step = 1; step <= 6; step++) {
          page.currentStep = step;
          const el = render(fixture);
          expect(el.querySelector('[aria-current="step"]')?.textContent).toBeTruthy();
        }
        const el = render(fixture);
        expect(el.querySelector('app-review-summary')).not.toBeNull();
        expect(el.querySelector('.rw-submit')).not.toBeNull();
        expect(el.querySelector('.rw-back')).not.toBeNull();
      },
    );

    it('shows the declaration error and the signature pad on step 5 after a failed attempt', () => {
      // Arrange
      const fixture = create('reg_simplified_ui');
      flushInitial();
      const page = fixture.componentInstance;
      page.currentStep = 5;
      page.submitAttempted = true;

      // Act
      const el = render(fixture);

      // Assert
      expect(el.querySelector('.declaration-box .field-error')?.textContent).toContain(
        t('registration.declaration.consentRequired'),
      );
      expect(el.querySelector('app-signature-pad')).not.toBeNull();
    });

    it('toggles the declaration via the checkbox', () => {
      const fixture = create();
      flushInitial();
      const page = fixture.componentInstance;
      page.currentStep = 5;
      const box = render(fixture).querySelector<HTMLInputElement>('.declaration-box input')!;

      box.dispatchEvent(new Event('change'));

      expect(page.form.get('declarationAccepted')?.value).toBe(true);
    });

    it('lists validation errors in the alert box when next is blocked', () => {
      // Arrange
      const fixture = create();
      flushInitial();
      const page = fixture.componentInstance;

      // Act
      page.nextStep();
      const el = render(fixture);

      // Assert
      expect(page.currentStep).toBe(1);
      const items = el.querySelectorAll('.error-box li');
      expect(items.length).toBeGreaterThan(5);
      expect(el.textContent).toContain(t('registration.validation.fullNameRequired'));
    });

    it('shows the server error box', () => {
      const fixture = create();
      flushInitial();
      fixture.componentInstance.serverError = 'boom';
      expect(render(fixture).querySelector('.error-box')?.textContent).toContain('boom');
    });
  });

  describe('member step validation', () => {
    it('flags an invalid mobile and email, and every missing address part', () => {
      const fixture = create();
      flushInitial();
      const page = fixture.componentInstance;
      fillMember(page);
      page.form.patchValue({ mobile: '123', email: 'nope' });
      page.form.get('currentAddress')!.patchValue({
        division: '',
        district: '',
        upazila: '',
        postOffice: '',
        road: '',
        house: '',
      });

      page.goToStep(2);

      expect(page.errors).toContain(t('registration.validation.mobileInvalid'));
      expect(page.errors).toContain(t('registration.validation.emailInvalid'));
      expect(
        page.errors.filter((e) => e.startsWith(t('registration.validation.currentAddressLabel')))
          .length,
      ).toBe(6);
    });

    it('does not require the road when reg_road_optional is on', () => {
      const fixture = create('reg_road_optional');
      flushInitial();
      const page = fixture.componentInstance;
      fillMember(page);
      page.form.get('currentAddress.road')!.setValue('');

      page.goToStep(2);

      expect(page.errors).toEqual([]);
      expect(page.currentStep).toBe(2);
    });
  });

  describe('property step validation', () => {
    function errorsAtStep2(
      over: Record<string, unknown>,
      withFile = true,
      ...flags: FeatureFlagKey[]
    ) {
      const fixture = create(...flags);
      flushInitial();
      const page = fixture.componentInstance;
      fillMember(page);
      page.goToStep(2);
      addProperty(page, over, withFile);
      page.goToStep(3);
      return page;
    }

    it('requires a property count', () => {
      const fixture = create();
      flushInitial();
      const page = fixture.componentInstance;
      fillMember(page);
      page.goToStep(2);
      page.form.patchValue({ propertyCount: null });
      page.goToStep(3);
      expect(page.errors).toEqual([t('registration.validation.propertyCountRequired')]);
    });

    it('requires type, ownership and quantities', () => {
      const page = errorsAtStep2({
        propertyType: [],
        ownership: '',
        landQuantity: '',
        myShareQuantity: '',
      });
      const joined = page.errors.join('|');
      expect(joined).toContain(t('registration.validation.propertyTypeRequired'));
      expect(joined).toContain(t('registration.validation.ownershipRequired'));
      expect(joined).toContain(t('registration.validation.landQuantityRequired'));
      expect(joined).toContain(t('registration.validation.myShareQuantityRequired'));
    });

    it('rejects non-positive quantities', () => {
      const page = errorsAtStep2({ landQuantity: '-1', myShareQuantity: 'abc' });
      const joined = page.errors.join('|');
      expect(joined).toContain(t('registration.validation.landQuantityInvalid'));
      expect(joined).toContain(t('registration.validation.myShareQuantityInvalid'));
    });

    it('rejects a share above the total', () => {
      const second = errorsAtStep2({ landQuantity: '1', myShareQuantity: '2' });
      expect(second.errors.join('|')).toContain(
        t('registration.validation.myShareQuantityExceedsTotal'),
      );
    });

    it('requires a joint owner count for joint ownership', () => {
      const page = errorsAtStep2({ ownership: 'যৌথ', jointOwnerCount: 0 });
      expect(page.errors.join('|')).toContain(t('registration.validation.jointOwnerCountRequired'));
    });

    it('requires a file for every ticked document', () => {
      const page = errorsAtStep2({}, false);
      expect(page.errors.join('|')).toContain(
        t('registration.validation.docFileRequired', { docType: 'খতিয়ান/পর্চা' }),
      );
    });
  });

  describe('contact and payment step validation', () => {
    function atStep(page: RegistrationPageComponent, step: number): void {
      fillMember(page);
      addProperty(page);
      page.currentStep = step;
    }

    it('reports missing urgent contact and nominee fields, then invalid mobiles', () => {
      const fixture = create();
      flushInitial();
      const page = fixture.componentInstance;
      atStep(page, 3);

      page.nextStep();
      const missing = page.errors.join('|');
      expect(missing).toContain(t('registration.validation.urgentContactLabel'));
      expect(missing).toContain(t('registration.validation.nameRequired'));

      page.form.patchValue({ urgentContactName: 'ক', urgentContactMobile: '12' });
      page.nominees.at(0).patchValue({ name: 'খ', mobile: '12' });
      page.nextStep();
      expect(
        page.errors.filter((e) => e.endsWith(t('registration.validation.mobileInvalid'))).length,
      ).toBe(2);
    });

    it('requires fee, subscription and method, then the account for account-backed methods', () => {
      const fixture = create();
      flushInitial();
      const page = fixture.componentInstance;
      atStep(page, 4);
      page.form.patchValue({ admissionFee: null, subscription: null, paymentMethod: '' });

      page.nextStep();
      expect(page.errors).toEqual([
        t('registration.payment.admissionFeeRequired'),
        t('registration.payment.subscriptionRequired'),
        t('registration.payment.paymentMethodRequired'),
      ]);

      page.config.set({ consentVersion: 'v', paymentAccounts: [account('bkash')] });
      page.form.patchValue({
        admissionFee: 500,
        subscription: 60,
        paymentMethod: 'bkash',
        paymentAccountId: null,
      });
      page.nextStep();
      expect(page.errors).toEqual([t('paymentAccounts.required')]);
    });
  });

  describe('navigation', () => {
    it('goes back a step and stays on step 1', () => {
      const fixture = create();
      flushInitial();
      const page = fixture.componentInstance;
      page.currentStep = 3;
      page.prevStep();
      expect(page.currentStep).toBe(2);
      page.currentStep = 1;
      page.prevStep();
      expect(page.currentStep).toBe(1);
    });

    it('jumps back to an earlier step from the stepper without validating', () => {
      const fixture = create();
      flushInitial();
      const page = fixture.componentInstance;
      page.currentStep = 4;
      const buttons = render(fixture).querySelectorAll<HTMLButtonElement>('.rw-step-btn');
      buttons[1].click();
      expect(page.currentStep).toBe(2);
    });
  });

  describe('admission fee and config loading', () => {
    it('flags a fee error when the setting is missing, and recovers on retry', () => {
      const fixture = create();
      flushInitial({});
      const page = fixture.componentInstance;
      expect(page.feeError()).toBe(true);
      expect(render(fixture).querySelector<HTMLButtonElement>('.rw-next')!.disabled).toBe(true);

      page.loadAdmissionFee();
      http.expectOne((r) => r.url.endsWith('/public/fee-settings')).flush({ admission_fee: 700 });

      expect(page.feeError()).toBe(false);
      expect(page.form.get('admissionFee')?.value).toBe(700);
    });

    it('flags a fee error when the request fails', () => {
      const fixture = create();
      http
        .match(() => true)
        .forEach((r) => {
          if (r.request.url.endsWith('/public/fee-settings'))
            r.flush('x', { status: 500, statusText: 'err' });
        });
      expect(fixture.componentInstance.feeError()).toBe(true);
      expect(fixture.componentInstance.feeLoading()).toBe(false);
    });

    it('flags a config error and reloads on retry', () => {
      const fixture = create();
      http
        .match(() => true)
        .forEach((r) => {
          if (r.request.url.endsWith('/public/registration-config'))
            r.flush('x', { status: 500, statusText: 'err' });
        });
      const page = fixture.componentInstance;
      expect(page.configError()).toBe(true);

      page.retryConfig();
      http
        .expectOne((r) => r.url.endsWith('/public/registration-config'))
        .flush({ consent_version: 'v2', payment_accounts: [] });

      expect(page.configError()).toBe(false);
      expect(page.config()?.consentVersion).toBe('v2');
    });
  });

  describe('submit', () => {
    function readyToSubmit(...flags: FeatureFlagKey[]) {
      const fixture = create(...flags);
      flushInitial();
      const page = fixture.componentInstance;
      fillAll(page);
      page.currentStep = 6;
      return { fixture, page };
    }

    it('jumps to the first invalid step when the form is incomplete', () => {
      const fixture = create();
      flushInitial();
      const page = fixture.componentInstance;
      fillMember(page);
      page.currentStep = 6;

      page.onSubmit();

      expect(page.currentStep).toBe(2);
      expect(page.submitAttempted).toBe(true);
    });

    // Regression: goToStep() clears `errors` on a backward jump, so onSubmit must jump first.
    it('keeps the client error list after jumping back to the invalid step', () => {
      const fixture = create();
      flushInitial();
      const page = fixture.componentInstance;
      fillMember(page);
      page.currentStep = 6;

      page.onSubmit();

      expect(page.errors.length).toBeGreaterThan(0);
    });

    it('jumps back to step 5 when only the declaration is missing', () => {
      const { page } = readyToSubmit();
      page.form.patchValue({ declarationAccepted: false });
      page.onSubmit();
      expect(page.currentStep).toBe(5);
      http.expectNone((r) => r.url.endsWith('/submissions'));
    });

    it('ignores a second submit while one is in flight', () => {
      const { page } = readyToSubmit();
      page.submitting = true;
      page.onSubmit();
      http.expectNone((r) => r.url.endsWith('/submissions'));
    });

    it('shows the confirmation on success and returns home on acknowledge', () => {
      // Arrange
      const { fixture, page } = readyToSubmit();
      const router = TestBed.inject(Router);
      const nav = vi.spyOn(router, 'navigateByUrl').mockResolvedValue(true);

      // Act
      page.onSubmit();
      expect(render(fixture).querySelector('.rw-submit')!.textContent).toContain(
        t('registration.nav.submitting'),
      );
      http.expectOne((r) => r.url.endsWith('/submissions')).flush({ id: 42, status: 'pending' });
      const el = render(fixture);

      // Assert
      expect(page.success).toEqual({ id: '42' });
      expect(el.querySelector('app-confirmation')).not.toBeNull();
      page.onConfirmationAcknowledged();
      expect(page.success).toBeNull();
      expect(nav).toHaveBeenCalledWith('/');
    });

    it('keeps an empty id when the server omits it', () => {
      const { page } = readyToSubmit();
      page.onSubmit();
      http.expectOne((r) => r.url.endsWith('/submissions')).flush({ status: 'pending' });
      expect(page.success).toEqual({ id: '' });
    });

    it.each([
      ['ALREADY_REGISTERED', true],
      ['REJECTED_CAN_RESUBMIT', true],
      ['APPLICATION_PENDING', false],
    ])('handles a 409 %s duplicate (login redirect: %s)', (code, goesToLogin) => {
      const { fixture, page } = readyToSubmit();
      const nav = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);

      page.onSubmit();
      http
        .expectOne((r) => r.url.endsWith('/submissions'))
        .flush(
          { detail: { success: false, code, message: 'dup' } },
          { status: 409, statusText: 'Conflict' },
        );
      render(fixture);

      expect(page.duplicateSubmission?.code).toBe(code);
      page.dismissDuplicateSubmission();
      expect(page.duplicateSubmission).toBeNull();
      if (goesToLogin) expect(nav).toHaveBeenCalledWith(['/login']);
      else expect(nav).not.toHaveBeenCalled();
    });

    it('shows a generic server error and stays on the step when no step is mapped', () => {
      const { fixture, page } = readyToSubmit();
      page.onSubmit();
      http
        .expectOne((r) => r.url.endsWith('/submissions'))
        .flush('x', { status: 500, statusText: 'err' });
      const el = render(fixture);
      expect(page.currentStep).toBe(6);
      expect(page.errors.length).toBe(1);
      expect(el.querySelector('.error-box li')).not.toBeNull();
    });
  });

  describe('correction mode', () => {
    it('shows the banner, marks flagged steps and uses the resubmit labels', () => {
      const fixture = create();
      flushInitial();
      const page = fixture.componentInstance;
      page.correction = { reason: 'fix it', fieldLabelKeys: [], steps: [2], round: 1 };
      page.currentStep = 6;

      const el = render(fixture);

      expect(el.querySelector('app-correction-banner')).not.toBeNull();
      expect(el.querySelectorAll('.needs-fix').length).toBe(1);
      expect(page.stepNeedsFix(2)).toBe(true);
      expect(page.submitLabelKey).toBe('application.edit.resubmit');
      page.submitting = true;
      expect(page.submitLabelKey).toBe('application.edit.resubmitting');
      expect(page.showAutosaveChip).toBe(false);
    });
  });

  describe('draft restore', () => {
    it('restores the draft step, shows the toast, and can dismiss or discard it', async () => {
      // Arrange
      configure([]);
      const drafts = TestBed.inject(RegistrationDraftService);
      vi.spyOn(drafts, 'peekDraft').mockReturnValue({ currentStep: 3 } as never);
      vi.spyOn(drafts, 'restore').mockImplementation(() => undefined);
      vi.spyOn(drafts, 'restoreFiles').mockImplementation(async (form) => {
        form.get('memberPhoto')?.setValue(DATA_URL);
      });

      // Act
      const fixture = mount();
      flushInitial();
      await fixture.whenStable();
      const page = fixture.componentInstance;
      const el = render(fixture);

      // Assert
      expect(page.currentStep).toBe(3);
      expect(page.memberPhotoPreview()).toBe(DATA_URL);
      const toastButtons = el.querySelectorAll<HTMLButtonElement>('.draft-toast button');
      toastButtons[1].click();
      expect(page.showDraftRestoredToast).toBe(false);

      page.showDraftRestoredToast = true;
      render(fixture).querySelector<HTMLButtonElement>('.draft-toast button')!.click();
      expect(page.currentStep).toBe(1);
      expect(page.memberPhotoPreview()).toBe('');
    });
  });

  describe('photo and signature', () => {
    function photoEvent(file?: File): Event {
      const input = document.createElement('input');
      Object.defineProperty(input, 'files', { value: file ? [file] : [] });
      return { target: input } as unknown as Event;
    }

    it('ignores an empty pick', async () => {
      const page = create().componentInstance;
      flushInitial();
      await page.onPhotoChange(photoEvent());
      expect(page.photoBusy()).toBe(false);
      expect(page.serverError).toBeNull();
    });

    it('rejects a non-image file', async () => {
      const page = create().componentInstance;
      flushInitial();
      await page.onPhotoChange(photoEvent(new File(['x'], 'a.pdf', { type: 'application/pdf' })));
      expect(page.serverError).toBe(t('registration.memberInfo.photoTypeError'));
    });

    it('rejects a photo above the size limit', async () => {
      const page = create().componentInstance;
      flushInitial();
      const big = new File([new Uint8Array(3 * 1024 * 1024 + 1)], 'a.jpg', { type: 'image/jpeg' });
      await page.onPhotoChange(photoEvent(big));
      expect(page.serverError).toBe(t('registration.memberInfo.photoSizeError'));
      expect(page.photoBusy()).toBe(false);
    });

    it('stores a valid photo as a data URL and clears it again', async () => {
      const page = create().componentInstance;
      flushInitial();
      await page.onPhotoChange(photoEvent(new File(['abc'], 'a.jpg', { type: 'image/jpeg' })));
      expect(page.memberPhotoPreview()).toMatch(/^data:image\/jpeg/);
      expect(page.form.get('memberPhoto')?.value).toBe(page.memberPhotoPreview());

      page.clearPhoto();
      expect(page.memberPhotoPreview()).toBe('');
      page.form.get('memberSignature')?.setValue('sig');
      page.clearSignature();
      expect(page.form.get('memberSignature')?.value).toBe('');
    });
  });

  it('exposes nominee array helpers and a step name key', () => {
    const page = create().componentInstance;
    flushInitial();
    page.nominees.push(buildNomineeGroup(fb));
    expect(page.nominees.length).toBe(2);
    expect(page.currentStepNameKey).toBe('registration.simplified.stepNames.1');
    expect(page.stepDescriptionKey(2)).toBe('registration.stepper.descriptions.2');
  });
});
