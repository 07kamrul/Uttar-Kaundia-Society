import { ChangeDetectionStrategy, Component, input } from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';
import type { CorrectionContext } from '../../registration-page.component';

/** Rejection reason + sections to fix, shown above the wizard while correcting. */
@Component({
  selector: 'app-correction-banner',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe],
  template: `
    <aside class="cb" role="note" aria-labelledby="cb-title">
      <p id="cb-title" class="cb-title">
        {{ 'application.edit.bannerTitle' | translate: { n: context().round } }}
      </p>
      @if (context().reason) {
        <p class="cb-reason">
          <strong>{{ 'application.status.reasonLabel' | translate }}:</strong>
          {{ context().reason }}
        </p>
      }
      @if (context().fieldLabelKeys.length) {
        <p class="cb-sub">{{ 'application.edit.fixThese' | translate }}</p>
        <ul class="cb-fields">
          @for (key of context().fieldLabelKeys; track key) {
            <li>{{ key | translate }}</li>
          }
        </ul>
      }
      <p class="cb-hint">{{ 'application.edit.stepHint' | translate }}</p>
    </aside>
  `,
  styles: [
    `
      .cb {
        margin: 0;
        padding: var(--space-md) var(--space-lg);
        border-radius: var(--radius-lg);
        border: 1px solid var(--color-error);
        border-left-width: 4px;
        background: var(--color-error-container);
        color: var(--color-on-surface);
        font: var(--text-body-md);
      }
      .cb-title {
        margin: 0 0 var(--space-xs);
        font: var(--text-headline-sm);
        color: var(--color-on-error-container);
      }
      .cb-reason {
        margin: 0 0 var(--space-sm);
        white-space: pre-line;
        overflow-wrap: anywhere;
      }
      .cb-sub {
        margin: 0 0 var(--space-xs);
        font: var(--text-label-lg);
      }
      .cb-fields {
        display: flex;
        flex-wrap: wrap;
        gap: var(--space-xs);
        list-style: none;
        margin: 0 0 var(--space-sm);
        padding: 0;
      }
      .cb-fields li {
        padding: 2px var(--space-sm);
        border-radius: var(--radius-full);
        font: var(--text-label-sm);
        background: var(--color-surface);
        border: 1px solid var(--color-error);
      }
      .cb-hint {
        margin: 0;
        font: var(--text-label-sm);
        color: var(--color-on-surface-variant);
      }
    `,
  ],
})
export class CorrectionBannerComponent {
  readonly context = input.required<CorrectionContext>();
}
