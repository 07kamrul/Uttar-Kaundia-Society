import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';
import { LanguageService, type LanguageCode } from '../../core/services/language.service';

/** "বাংলা | English" segmented control for the header (nav_five_areas). */
@Component({
  selector: 'app-lang-switch',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe],
  template: `
    <div class="lang-switch" role="group" [attr.aria-label]="'nav.language' | translate">
      @for (code of codes; track code) {
        <button
          type="button"
          class="lang-btn"
          [attr.data-testid]="'lang-' + code"
          [attr.aria-pressed]="lang.lang() === code"
          [class.is-active]="lang.lang() === code"
          (click)="choose(code)"
        >
          {{ 'lang.' + code | translate }}
        </button>
      }
    </div>
  `,
  styles: `
    .lang-switch {
      display: inline-flex;
      padding: 2px;
      gap: 2px;
      border: 1px solid var(--color-outline);
      border-radius: var(--radius-full);
      background: var(--color-background);
    }
    .lang-btn {
      min-height: var(--touch-target-dense);
      white-space: nowrap;
      padding: 0 var(--space-md);
      border: 0;
      border-radius: var(--radius-full);
      background: transparent;
      color: var(--color-on-surface-variant);
      font: var(--text-label-lg);
      cursor: pointer;
      transition:
        background-color var(--motion-state),
        color var(--motion-state);
    }
    .lang-btn:hover:not(.is-active) {
      background: var(--color-primary-container);
      color: var(--color-on-primary-container);
    }
    .lang-btn:focus-visible {
      outline: 2px solid var(--color-primary);
      outline-offset: 1px;
    }
    .lang-btn.is-active {
      background: var(--color-primary);
      color: var(--color-on-primary);
      font-weight: 700;
    }
    @media (prefers-reduced-motion: reduce) {
      .lang-btn {
        transition: none;
      }
    }
  `,
})
export class LangSwitchComponent {
  readonly lang = inject(LanguageService);
  readonly codes: readonly LanguageCode[] = ['bn', 'en'];

  choose(code: LanguageCode): void {
    if (this.lang.lang() !== code) this.lang.setLang(code);
  }
}
