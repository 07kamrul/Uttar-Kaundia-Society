import {
  ChangeDetectionStrategy,
  ChangeDetectorRef,
  Component,
  DestroyRef,
  type Signal,
  computed,
  inject,
} from '@angular/core';
import { takeUntilDestroyed, toSignal } from '@angular/core/rxjs-interop';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { TranslatePipe, TranslateService } from '@ngx-translate/core';
import { PasswordFieldComponent } from '../../../../shared/password-field/password-field.component';
import { AuthService } from '../../../../core/services/auth.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { errorCodeOf } from '../../../../core/errors/user-error';
import { passwordPolicyFor } from '../../../member/pages/change-password/change-password.component';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { AuthLayoutComponent } from '../../components/auth-layout/auth-layout.component';

/** Same minimum the server enforces (v1 and v2). */
const MIN_PASSWORD_LENGTH = 8;

export type ChecklistRule = 'minLength' | 'hasDigit' | 'matches';

export interface ChecklistItem {
  readonly rule: ChecklistRule;
  readonly met: boolean;
}

interface PasswordValues {
  newPassword?: string | null;
  confirmPassword?: string | null;
}

/**
 * Live password checklist. v1 mirrors the server rule (8+ characters and a
 * digit); v2 is length-only. The common-password blocklist is server-only, so
 * it is not listed here. Informational: it never changes form validity.
 */
export function passwordChecklist(values: PasswordValues, policyV2: boolean): ChecklistItem[] {
  const next = values.newPassword ?? '';
  const confirm = values.confirmPassword ?? '';
  const items: ChecklistItem[] = [{ rule: 'minLength', met: next.length >= MIN_PASSWORD_LENGTH }];
  if (!policyV2) items.push({ rule: 'hasDigit', met: /\d/.test(next) });
  items.push({ rule: 'matches', met: confirm.length > 0 && confirm === next });
  return items;
}

/** The server codes the password pages map to their own plain message. */
const PASSWORD_SERVER_CODES: ReadonlySet<string> = new Set([
  'PASSWORD_TOO_SHORT',
  'PASSWORD_TOO_COMMON',
  'PASSWORD_BREACHED',
  'PASSWORD_SAME_AS_CURRENT',
  'PASSWORD_TOO_WEAK',
]);

@Component({
  selector: 'app-reset-password',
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
  templateUrl: './reset-password.component.html',
  styleUrls: ['../../auth-form.scss', './reset-password.component.scss'],
})
export class ResetPasswordComponent {
  token = '';
  tokenMissing = false;
  form: FormGroup;
  error = '';
  submitting = false;
  submitAttempted = false;
  resetDone = false;
  /** password_policy_v2: length-only client check, different hint. */
  readonly policyV2: boolean;

  /** Rules ticked off live as the user types. */
  readonly checklist: Signal<ChecklistItem[]>;

  private readonly cdr = inject(ChangeDetectorRef);
  private readonly destroyRef = inject(DestroyRef);

  constructor(
    private fb: FormBuilder,
    private auth: AuthService,
    private route: ActivatedRoute,
    private translate: TranslateService,
    private flags: FeatureFlagService,
  ) {
    this.policyV2 = this.flags.isEnabled('password_policy_v2');
    this.token = this.route.snapshot.queryParamMap.get('token') ?? '';
    this.tokenMissing = this.token.trim().length === 0;
    this.form = this.fb.group(
      {
        // v1 = today: no client-side policy check on reset (server-only).
        // v2 = length-only check, so the obvious failures never reach the API.
        newPassword: [
          '',
          this.policyV2 ? [Validators.required, passwordPolicyFor(true)] : [Validators.required],
        ],
        confirmPassword: ['', Validators.required],
      },
      {
        validators: (group) =>
          group.value.newPassword !== group.value.confirmPassword ? { mismatch: true } : null,
      },
    );
    const values = toSignal(this.form.valueChanges, { initialValue: this.form.value });
    this.checklist = computed(() => passwordChecklist(values(), this.policyV2));
  }

  showError(controlName: string): boolean {
    const control = this.form.get(controlName);
    return !!control && control.invalid && (control.touched || this.submitAttempted);
  }

  errorMessage(controlName: string): string {
    if (controlName === 'confirmPassword' && this.form.hasError('mismatch')) {
      return this.translate.instant('auth.resetPassword.mismatchError');
    }
    return this.translate.instant('auth.resetPassword.passwordRequiredError');
  }

  passwordHintVisible(): boolean {
    const control = this.form.get('newPassword');
    return !!control && control.invalid && (control.touched || this.submitAttempted);
  }

  /** Flag-aware hint: v1 mentions the digit, v2 only the length. */
  get hintKey(): string {
    return this.policyV2 ? 'auth.resetPassword.passwordHintV2' : 'auth.resetPassword.passwordHint';
  }

  onSubmit(): void {
    this.submitAttempted = true;
    if (this.form.invalid) return;
    this.error = '';
    this.submitting = true;
    this.auth
      .resetPassword(this.token, this.form.value.newPassword)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: () => {
          this.submitting = false;
          this.resetDone = true;
          this.cdr.markForCheck();
        },
        error: (err) => {
          this.submitting = false;
          const code = errorCodeOf(err);
          if (err?.status === 422 && code !== null && PASSWORD_SERVER_CODES.has(code)) {
            this.error = this.translate.instant(`errors.code.${code}`);
          } else if (err?.status === 422) {
            this.error = this.translate.instant('auth.resetPassword.weakPasswordError');
          } else if (err?.status === 400) {
            this.error = this.translate.instant('auth.resetPassword.invalidTokenError');
          } else {
            this.error = this.translate.instant('auth.resetPassword.errors.resetFailed');
          }
          this.cdr.markForCheck();
        },
      });
  }
}
