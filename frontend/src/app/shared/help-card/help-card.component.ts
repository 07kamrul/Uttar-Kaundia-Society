import { ChangeDetectionStrategy, Component, computed, inject, input } from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';
import { HelplineService } from '../../core/services/helpline.service';
import { IconComponent } from '../icon/icon.component';
import { describePhone } from '../phone/phone-format';
import { PhoneTextPipe } from '../phone/phone-text.pipe';

/**
 * In-page "সাহায্য" card with a call button to the society helpline. Renders
 * nothing until the admin has set a dialable number.
 */
@Component({
  selector: 'app-help-card',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe, IconComponent, PhoneTextPipe],
  template: `
    @if (call(); as phone) {
      <section class="hc" [attr.aria-labelledby]="headingId">
        <h2 class="hc-title" [id]="headingId">{{ titleKey() | translate }}</h2>
        <p class="hc-body">{{ bodyKey() | translate }}</p>
        @if (helpline().hoursText; as hours) {
          <p class="hc-hours">{{ hours }}</p>
        }
        <a class="hc-call" data-testid="help-card-call" [href]="phone.telHref">
          <app-icon name="phone" [size]="20" />
          <span>{{ 'help.call' | translate }}</span>
          <span class="hc-number">{{ helpline().phone | phoneText }}</span>
        </a>
      </section>
    }
  `,
  styles: `
    :host {
      display: block;
    }
    .hc {
      display: flex;
      flex-direction: column;
      gap: var(--space-sm);
      padding: var(--space-lg);
      border: 1px solid var(--color-outline);
      border-radius: var(--radius-lg);
      background: var(--color-primary-container);
      color: var(--color-on-primary-container);
    }
    .hc-title {
      margin: 0;
      font: var(--text-headline-sm);
    }
    .hc-body,
    .hc-hours {
      margin: 0;
      font: var(--text-body-md);
    }
    .hc-hours {
      color: var(--color-on-surface-variant);
    }
    .hc-call {
      display: inline-flex;
      flex-wrap: wrap;
      align-items: center;
      justify-content: center;
      gap: var(--space-xs) var(--space-sm);
      min-height: var(--touch-target);
      padding: var(--space-xs) var(--space-md);
      border-radius: var(--radius-md);
      background: var(--color-primary);
      color: var(--color-on-primary);
      font: var(--text-label-lg);
      text-decoration: none;
      transition: background-color var(--motion-state);
    }
    .hc-call:hover {
      background: var(--color-primary-hover);
    }
    .hc-call:focus-visible {
      outline: 3px solid var(--color-gold);
      outline-offset: 2px;
    }
    .hc-number {
      font-variant-numeric: tabular-nums;
    }
    @media (prefers-reduced-motion: reduce) {
      .hc-call {
        transition: none;
      }
    }
  `,
})
export class HelpCardComponent {
  private readonly service = inject(HelplineService);

  readonly titleKey = input.required<string>();
  readonly bodyKey = input.required<string>();

  protected readonly headingId = `help-card-${nextId++}`;
  protected readonly helpline = this.service.helpline;
  /** Only a recognised, dialable number gets a button. */
  protected readonly call = computed(() => {
    const line = this.helpline();
    const phone = line.enabled ? describePhone(line.phone) : null;
    return phone?.telHref ? phone : null;
  });

  constructor() {
    this.service.ensureLoaded();
  }
}

let nextId = 0;
