import { ChangeDetectionStrategy, Component, input } from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';

/**
 * stitch v3 page header: h1 title, optional subtitle, and an actions slot
 * (project buttons with the `actions` attribute). Uses the global
 * `.page-header` / `.page-title` / `.page-subtitle` styles.
 */
@Component({
  selector: 'app-page-header',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe],
  template: `
    <header class="page-header">
      <div class="page-header-text">
        <h1 class="page-title page-header-title">{{ titleKey() | translate }}</h1>
        @if (subtitleKey(); as subtitle) {
          <p class="page-subtitle page-header-subtitle">{{ subtitle | translate }}</p>
        }
      </div>
      <div class="page-header-actions"><ng-content select="[actions]" /></div>
    </header>
  `,
  styles: `
    :host {
      display: block;
    }
    .page-header-text {
      min-width: 0;
    }
    .page-header-actions {
      display: flex;
      flex-wrap: wrap;
      gap: var(--space-sm);
    }
    .page-header-actions:empty {
      display: none;
    }
  `,
})
export class PageHeaderComponent {
  readonly titleKey = input.required<string>();
  readonly subtitleKey = input<string | null>(null);
}
