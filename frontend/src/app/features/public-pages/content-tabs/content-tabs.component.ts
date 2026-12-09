import { ChangeDetectionStrategy, Component, input } from '@angular/core';
import { RouterLink } from '@angular/router';
import { TranslatePipe } from '@ngx-translate/core';

export type ContentTab = 'notices' | 'events';

/**
 * Page heading "নোটিশ ও অনুষ্ঠান" with the নোটিশ | অনুষ্ঠান segmented control.
 * The two tabs are real links (each list is its own route), so the current one
 * is marked with aria-current rather than tab-panel ARIA.
 */
@Component({
  selector: 'app-content-tabs',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [RouterLink, TranslatePipe],
  template: `
    <div class="content-head">
      <h1 class="content-title">{{ 'contentHub.title' | translate }}</h1>
      <nav
        class="segmented"
        data-testid="content-tabs"
        [attr.aria-label]="'contentHub.tabsLabel' | translate"
      >
        <a
          routerLink="/notices"
          class="segment"
          [class.is-active]="active() === 'notices'"
          [attr.aria-current]="active() === 'notices' ? 'page' : null"
          >{{ 'nav.notices' | translate }}</a
        >
        <a
          routerLink="/events"
          class="segment"
          [class.is-active]="active() === 'events'"
          [attr.aria-current]="active() === 'events' ? 'page' : null"
          >{{ 'nav.events' | translate }}</a
        >
      </nav>
    </div>
  `,
  styles: `
    :host {
      display: block;
    }
    .content-head {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      justify-content: space-between;
      gap: var(--space-md);
    }
    .content-title {
      margin: 0;
      font: var(--text-headline-lg);
      color: var(--color-on-background);
      overflow-wrap: anywhere;
    }
    .segmented {
      display: inline-flex;
      padding: var(--space-xs);
      border-radius: var(--radius-full);
      background: var(--color-surface);
      border: 1px solid var(--color-outline);
    }
    .segment {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      min-height: var(--touch-target);
      padding: 0 var(--space-lg);
      border-radius: var(--radius-full);
      font: var(--text-label-lg);
      color: var(--color-on-surface-variant);
      text-decoration: none;
      transition:
        background-color var(--motion-state),
        color var(--motion-state);
    }
    .segment:hover {
      color: var(--color-primary);
    }
    .segment.is-active {
      background: var(--color-primary);
      color: var(--color-on-primary);
    }
    .segment:focus-visible {
      outline: 2px solid var(--color-primary);
      outline-offset: 2px;
    }
    @media (max-width: 639.98px) {
      .segmented {
        width: 100%;
      }
      .segment {
        flex: 1;
      }
    }
  `,
})
export class ContentTabsComponent {
  readonly active = input.required<ContentTab>();
}
