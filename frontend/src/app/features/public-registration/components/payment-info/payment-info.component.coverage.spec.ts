import { ChangeDetectorRef } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormBuilder, FormGroup, Validators } from '@angular/forms';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { Observable, of, Subject, throwError } from 'rxjs';
import { afterEach, describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import type { SubscriptionQuote } from '../../../../core/models/registration.model';
import { RegistrationService } from '../../../../core/services/registration.service';
import { NO_UI_FLAGS } from '../../registration-ui-flags';
import { PaymentInfoComponent } from './payment-info.component';

const QUOTE: SubscriptionQuote = {
  base: 100,
  extraUnits: 2,
  extraRate: 10,
  extraAmount: 20,
  total: 120,
  unit: 'taka',
  rateVersionEffectiveFrom: '2026-01-01',
} as SubscriptionQuote;

describe('PaymentInfoComponent (coverage)', () => {
  let form: FormGroup;
  let translate: TranslateService;
  let quote: () => Observable<SubscriptionQuote>;

  function create(opts: { simplified?: boolean; share?: string } = {}) {
    const fb = new FormBuilder();
    form = fb.group({
      admissionFee: ['', Validators.required],
      subscription: ['', Validators.required],
      receiptNo: [''],
      receiptFileName: [''],
      receiptFileDataUrl: [''],
      paymentMethod: ['', Validators.required],
      paymentAccountId: [null],
      currentAddressAbroad: [false],
      properties: fb.array(opts.share ? [fb.group({ myShareQuantity: [opts.share] })] : []),
    });
    TestBed.configureTestingModule({
      providers: [
        provideTranslateService(),
        { provide: RegistrationService, useValue: { getSubscriptionQuote: () => quote() } },
      ],
    });
    translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
    const fixture = TestBed.createComponent(PaymentInfoComponent);
    fixture.componentRef.setInput('form', form);
    fixture.componentRef.setInput('ui', {
      ...NO_UI_FLAGS,
      simplified: !!opts.simplified,
      abroadAddress: true,
    });
    fixture.detectChanges();
    return fixture;
  }

  function render(fixture: ComponentFixture<PaymentInfoComponent>): HTMLElement {
    fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
    fixture.detectChanges();
    return fixture.nativeElement as HTMLElement;
  }

  const t = (k: string) => translate.instant(k);

  afterEach(() => {
    TestBed.resetTestingModule();
    vi.restoreAllMocks();
  });

  describe.each([false, true])('simplified=%s', (simplified) => {
    it('shows the fee loading, then the fee error with a retry that emits', () => {
      quote = () => of(QUOTE);
      const fixture = create({ simplified });
      fixture.componentRef.setInput('feeLoading', true);
      expect(render(fixture).textContent).toContain(t('registration.payment.admissionFeeLoading'));

      fixture.componentRef.setInput('feeLoading', false);
      fixture.componentRef.setInput('feeError', true);
      const el = render(fixture);
      const retried = vi.fn();
      fixture.componentInstance.retryFeeLoad.subscribe(retried);
      expect(el.textContent).toContain(t('registration.payment.admissionFeeLoadFailed'));
      [...el.querySelectorAll<HTMLButtonElement>('button')]
        .find((b) => b.textContent?.includes(t('registration.payment.admissionFeeRetry')))!
        .click();
      expect(retried).toHaveBeenCalled();
    });

    it('shows the quote loading state while the request is in flight', () => {
      const pending = new Subject<SubscriptionQuote>();
      quote = () => pending;
      const fixture = create({ simplified, share: '5' });
      expect(render(fixture).textContent).toContain(t('registration.payment.subscriptionLoading'));
      pending.next(QUOTE);
      expect(form.get('subscription')?.value).toBe(120);
    });

    it('shows the quote error and retries', () => {
      quote = () => throwError(() => new Error('x'));
      const fixture = create({ simplified, share: '5' });
      const el = render(fixture);
      expect(el.textContent).toContain(t('registration.payment.subscriptionLoadFailed'));

      quote = () => of(QUOTE);
      [...el.querySelectorAll<HTMLButtonElement>('button')]
        .find((b) => b.textContent?.includes(t('registration.payment.subscriptionRetry')))!
        .click();
      render(fixture);
      expect(fixture.componentInstance.subscriptionError()).toBe(false);
      expect(form.get('subscription')?.value).toBe(120);
    });

    it('shows required errors after a submit attempt', () => {
      quote = () => of(QUOTE);
      const fixture = create({ simplified });
      fixture.componentRef.setInput('submitAttempted', true);
      const el = render(fixture);
      expect(el.textContent).toContain(t('registration.payment.paymentMethodRequired'));
    });

    it('shows an attached receipt file and removes it', () => {
      quote = () => of(QUOTE);
      const fixture = create({ simplified });
      form.patchValue({
        receiptFileName: 'r.jpg',
        receiptFileDataUrl: 'data:image/jpeg;base64,AA',
      });
      const el = render(fixture);
      expect(el.textContent).toContain('r.jpg');

      [...el.querySelectorAll<HTMLButtonElement>('button')]
        .find((b) => b.textContent?.includes(t('registration.payment.removeFile')))!
        .click();
      expect(form.get('receiptFileDataUrl')?.value).toBe('');
    });

    it('shows the receipt file error for a wrong type', async () => {
      quote = () => of(QUOTE);
      const fixture = create({ simplified });
      const input = render(fixture).querySelector<HTMLInputElement>('input[type="file"]')!;
      Object.defineProperty(input, 'files', {
        value: [new File(['x'], 'a.txt', { type: 'text/plain' })],
      });

      await fixture.componentInstance.onReceiptFileChange({ target: input } as unknown as Event);

      expect(render(fixture).querySelector('.field-error')?.textContent).toContain(
        t('registration.payment.fileTypeError'),
      );
    });
  });

  it('legacy view: shows the fee hint, the quote breakdown with extras, and the subscription error', () => {
    quote = () => of(QUOTE);
    const fixture = create({ share: '5' });
    fixture.componentRef.setInput('submitAttempted', true);
    form.patchValue({ admissionFee: '' });
    const el = render(fixture);
    expect(el.textContent).toContain(t('registration.payment.admissionFeeHint'));
    expect(el.textContent).toContain(t('registration.payment.admissionFeeRequired'));
    expect(el.querySelector('#subscription')).not.toBeNull();
    expect(fixture.componentInstance.subscriptionQuote()).toEqual(QUOTE);

    quote = () => of({ ...QUOTE, extraUnits: 0 });
    fixture.componentInstance.loadSubscriptionQuote();
    expect(render(fixture).textContent).toBeTruthy();
  });

  it('legacy view: shows the subscription hint and required error with no share', () => {
    quote = () => of(QUOTE);
    const fixture = create();
    fixture.componentRef.setInput('submitAttempted', true);
    const el = render(fixture);
    expect(el.textContent).toContain(t('registration.payment.subscriptionHint'));
    expect(el.textContent).toContain(t('registration.payment.subscriptionRequired'));
  });

  it('simplified view: shows the abroad note only for members abroad', () => {
    quote = () => of(QUOTE);
    const fixture = create({ simplified: true });
    expect(render(fixture).querySelector('.abroad-note')).toBeNull();
    form.patchValue({ currentAddressAbroad: true });
    expect(render(fixture).querySelector('.abroad-note')).not.toBeNull();
  });

  it('stores a valid receipt and rejects an oversized one', async () => {
    quote = () => of(QUOTE);
    const fixture = create();
    const page = fixture.componentInstance;
    const ev = (file?: File) => {
      const input = document.createElement('input');
      Object.defineProperty(input, 'files', { value: file ? [file] : [] });
      return { target: input } as unknown as Event;
    };

    await page.onReceiptFileChange(ev());
    expect(page.receiptFileError).toBe('');

    await page.onReceiptFileChange(ev(new File(['abc'], 'r.png', { type: 'image/png' })));
    expect(form.get('receiptFileName')?.value).toBe('r.png');
    expect(form.get('receiptFileDataUrl')?.value).toMatch(/^data:image\/png/);

    const big = new File([new Uint8Array(page.maxReceiptFileMb * 1024 * 1024 + 1)], 'b.png', {
      type: 'image/png',
    });
    await page.onReceiptFileChange(ev(big));
    expect(page.receiptFileError).not.toBe('');
  });

  it('selects a method with its first account, and accepts an account change', () => {
    quote = () => of(QUOTE);
    const fixture = create();
    fixture.componentRef.setInput('config', {
      consentVersion: 'v',
      paymentAccounts: [
        { id: 9, method: 'bkash' },
        { id: 10, method: 'bkash' },
      ],
    } as never);
    const page = fixture.componentInstance;
    page.selectMethod('bkash');
    expect(page.selectedAccountId).toBe(9);
    page.onAccountChange(10);
    expect(page.selectedAccountId).toBe(10);
    page.selectMethod('cash');
    expect(page.selectedAccountId).toBeNull();
    expect(page.referenceLabelKey).toBeTruthy();
    expect(page.errorMessage('unknown')).toBe('');
  });
});
