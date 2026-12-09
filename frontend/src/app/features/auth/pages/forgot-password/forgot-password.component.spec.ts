import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { Subject, of, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import { AuthService } from '../../../../core/services/auth.service';
import { ForgotPasswordComponent } from './forgot-password.component';

function setup(requestPasswordReset: ReturnType<typeof vi.fn>) {
  TestBed.configureTestingModule({
    imports: [ForgotPasswordComponent],
    providers: [
      provideTranslateService(),
      provideRouter([]),
      { provide: AuthService, useValue: { requestPasswordReset } },
    ],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const fixture = TestBed.createComponent(ForgotPasswordComponent);
  fixture.detectChanges();
  return { fixture, c: fixture.componentInstance, el: fixture.nativeElement as HTMLElement };
}

describe('ForgotPasswordComponent', () => {
  it('labels the identifier field above the input', () => {
    const { el } = setup(vi.fn());
    const label = el.querySelector('label[for="forgot-identifier"]');
    expect(label?.textContent).toContain(bn.auth.forgotPassword.identifierLabel);
  });

  it('does not call the API while the form is empty', () => {
    const request = vi.fn();
    const { c } = setup(request);
    c.onSubmit();
    expect(request).not.toHaveBeenCalled();
  });

  it('sends the trimmed, lowercased identifier', () => {
    const request = vi.fn(() => new Subject<void>());
    const { c } = setup(request);
    c.form.setValue({ identifier: '  UKAMKS-12 ' });
    c.onSubmit();
    expect(request).toHaveBeenCalledWith('ukamks-12');
  });

  it('replaces the form with a "check your email" success state', () => {
    const { c, fixture, el } = setup(vi.fn(() => of(undefined)));
    c.form.setValue({ identifier: 'member@example.com' });
    c.onSubmit();
    fixture.detectChanges();

    const success = el.querySelector('[data-testid="check-email"]');
    expect(success?.getAttribute('role')).toBe('status');
    expect(success?.textContent).toContain(bn.auth.forgotPassword.checkEmailTitle);
    expect(success?.textContent).toContain(bn.auth.forgotPassword.sentMessage);
    expect(el.querySelector('form')).toBeNull();
  });

  it('keeps the form and shows an error banner when the request fails', () => {
    const { c, fixture, el } = setup(vi.fn(() => throwError(() => new Error('down'))));
    c.form.setValue({ identifier: 'member@example.com' });
    c.onSubmit();
    fixture.detectChanges();

    expect(el.querySelector('form')).not.toBeNull();
    expect(el.querySelector('[role="alert"]')?.textContent).toContain(
      bn.auth.forgotPassword.errors.requestFailed,
    );
    expect(el.querySelector('[data-testid="check-email"]')).toBeNull();
  });
});
