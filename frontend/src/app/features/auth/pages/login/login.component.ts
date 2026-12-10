import { HttpErrorResponse } from '@angular/common/http';
import {
  Component,
  ChangeDetectionStrategy,
  ChangeDetectorRef,
  DestroyRef,
  inject,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { TranslatePipe, TranslateService } from '@ngx-translate/core';
import { PasswordFieldComponent } from '../../../../shared/password-field/password-field.component';
import {
  AuthService,
  APPLICANT_CHANGE_PASSWORD,
  APPLICANT_HOME,
} from '../../../../core/services/auth.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { errorCodeOf, toUserMessageKey } from '../../../../core/errors/user-error';
import { safeReturnUrl } from '../../../../core/utils/safe-return-url';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { AuthLayoutComponent } from '../../components/auth-layout/auth-layout.component';

/** Which banner a failed login shows: red, gold-with-clock, or neutral offline. */
export type LoginErrorKind = 'invalid' | 'ambiguous' | 'rateLimited' | 'offline';

const LOGIN_ERROR_KEYS: Record<LoginErrorKind, string> = {
  invalid: 'auth.login.errorInvalidV2',
  ambiguous: 'errors.code.LOGIN_AMBIGUOUS_IDENTIFIER',
  rateLimited: 'auth.login.errorRateLimited',
  offline: 'errors.network',
};

@Component({
  selector: 'app-login',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    RouterLink,
    ReactiveFormsModule,
    TranslatePipe,
    PasswordFieldComponent,
    IconComponent,
    AuthLayoutComponent,
  ],
  templateUrl: './login.component.html',
  styleUrl: '../../auth-form.scss',
})
export class LoginComponent {
  form: FormGroup;
  error = '';
  errorKind: LoginErrorKind | null = null;
  submitting = false;
  submitAttempted = false;

  private readonly cdr = inject(ChangeDetectorRef);
  private readonly destroyRef = inject(DestroyRef);

  constructor(
    private fb: FormBuilder,
    private auth: AuthService,
    private router: Router,
    private route: ActivatedRoute,
    private translate: TranslateService,
  ) {
    this.form = this.fb.group({
      identifier: ['', Validators.required],
      password: ['', Validators.required],
    });
  }

  /**
   * Mobile, member email and member ID are all accepted identifiers now, so the
   * V2 label, helper and error wording apply unconditionally.
   */
  get byPhone(): boolean {
    return true;
  }

  get identifierLabel(): string {
    return 'auth.login.identifierLabelV2';
  }

  showError(controlName: string): boolean {
    const control = this.form.get(controlName);
    return !!control && control.invalid && (control.touched || this.submitAttempted);
  }

  errorMessage(controlName: string): string {
    const messages: Record<string, string> = {
      identifier: this.translate.instant('auth.login.identifierRequiredError'),
      password: this.translate.instant('auth.login.passwordRequiredError'),
    };
    return messages[controlName] ?? '';
  }

  /**
   * Status/code based kind of a failed login. A 409 carrying
   * LOGIN_AMBIGUOUS_IDENTIFIER asks for email/member ID; status 0 means the
   * request never reached the server. The server's raw detail text is never shown.
   */
  private loginErrorKind(err: unknown): LoginErrorKind {
    const status = err instanceof HttpErrorResponse ? err.status : -1;
    if (status === 0) return 'offline';
    if (status === 429) return 'rateLimited';
    if (status === 409 && errorCodeOf(err) === 'LOGIN_AMBIGUOUS_IDENTIFIER') return 'ambiguous';
    return 'invalid';
  }

  onSubmit(): void {
    this.submitAttempted = true;
    if (this.form.invalid) return;
    this.error = '';
    this.errorKind = null;
    this.submitting = true;
    const { identifier, password } = this.form.value;
    this.auth
      .login(identifier.trim().toLowerCase(), password)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (res) => {
          this.submitting = false;
          const returnUrl = safeReturnUrl(this.route.snapshot.queryParamMap.get('returnUrl'));
          if (res.role === 'applicant') {
            // Applicants only ever see their own application area.
            this.router.navigate([
              res.must_change_password ? APPLICANT_CHANGE_PASSWORD : APPLICANT_HOME,
            ]);
          } else if (res.must_change_password) {
            this.router.navigate(['/change-password']);
          } else if (returnUrl) {
            this.router.navigateByUrl(returnUrl);
          } else {
            this.router.navigate(['/dashboard']);
          }
          this.cdr.markForCheck();
        },
        error: (err: unknown) => {
          this.submitting = false;
          this.errorKind = this.loginErrorKind(err);
          // Status 0 is either "device offline" or "server down"; the shared
          // helper tells them apart so a server outage isn't blamed on the user.
          const key =
            this.errorKind === 'offline' ? toUserMessageKey(err) : LOGIN_ERROR_KEYS[this.errorKind];
          this.error = this.translate.instant(key);
          this.cdr.markForCheck();
        },
      });
  }
}
