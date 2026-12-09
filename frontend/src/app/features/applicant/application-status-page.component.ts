import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  OnInit,
  computed,
  inject,
  signal,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { Router, RouterLink } from '@angular/router';
import { TranslatePipe } from '@ngx-translate/core';
import { AuthService } from '../../core/services/auth.service';
import { correctionFieldInfo } from '../../core/models/application-review.model';
import { HelpCardComponent } from '../../shared/help-card/help-card.component';
import { IconComponent } from '../../shared/icon/icon.component';
import { LoadErrorComponent } from '../../shared/load-error/load-error.component';
import { BnDatePipe } from '../../shared/pipes/bn-pipes';
import { ApplicantService, type ApplicantApplication } from './applicant.service';
import { applicationView, reviewHistory } from './application-status.view';

type LoadState = 'loading' | 'ready' | 'error';

/** Where a logged-in applicant lands: status, what to fix, history, help. */
@Component({
  selector: 'app-application-status-page',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    TranslatePipe,
    RouterLink,
    BnDatePipe,
    IconComponent,
    HelpCardComponent,
    LoadErrorComponent,
  ],
  templateUrl: './application-status-page.component.html',
  styleUrl: './application-status-page.component.scss',
})
export class ApplicationStatusPageComponent implements OnInit {
  private readonly applicant = inject(ApplicantService);
  private readonly auth = inject(AuthService);
  private readonly router = inject(Router);
  private readonly destroyRef = inject(DestroyRef);

  readonly state = signal<LoadState>('loading');
  readonly error = signal<unknown>(null);
  readonly app = signal<ApplicantApplication | null>(null);
  /** Shown once after a successful resubmission (router state). */
  readonly justResubmitted = signal(false);

  readonly view = computed(() => {
    const app = this.app();
    return app ? applicationView(app) : null;
  });
  readonly history = computed(() => {
    const app = this.app();
    return app ? reviewHistory(app) : [];
  });
  readonly fieldsToFix = computed(() =>
    (this.app()?.correctionFields ?? []).map((key) => ({
      key,
      labelKey: correctionFieldInfo(key)?.labelKey ?? key,
    })),
  );
  readonly statusKey = computed(() => `application.status.${this.app()?.status ?? 'pending'}`);

  ngOnInit(): void {
    // Only the navigation that just happened counts. A `history.state`
    // fallback would survive a page reload and repeat the notice forever.
    const navState = this.router.getCurrentNavigation()?.extras.state as
      { resubmitted?: boolean } | undefined;
    this.justResubmitted.set(navState?.resubmitted === true);
    this.load();
  }

  load(): void {
    this.state.set('loading');
    this.error.set(null);
    this.applicant
      .getApplication()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (app) => {
          this.app.set(app);
          this.state.set('ready');
        },
        error: (err: unknown) => {
          this.error.set(err);
          this.state.set('error');
        },
      });
  }

  fieldLabelKey(key: string): string {
    return correctionFieldInfo(key)?.labelKey ?? key;
  }

  logout(): void {
    this.auth.logout();
    this.router.navigate(['/login']);
  }
}
