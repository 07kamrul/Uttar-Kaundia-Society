import { ChangeDetectionStrategy, Component, computed, input } from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';
import { IconComponent, type IconName } from '../icon/icon.component';

export type PillTone = 'success' | 'warning' | 'error' | 'info' | 'neutral';

const TONE_ICONS: Readonly<Record<PillTone, IconName>> = {
  success: 'check-circle',
  warning: 'clock',
  error: 'alert',
  info: 'check',
  neutral: 'clock',
};

/** stitch v3 status pill: icon + text, so status is never shown by colour alone. */
@Component({
  selector: 'app-status-pill',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe, IconComponent],
  template: `
    <span [class]="pillClass()">
      <span class="status-pill-icon" aria-hidden="true"
        ><app-icon [name]="iconName()" [size]="14"
      /></span>
      {{ labelKey() | translate }}
    </span>
  `,
  styles: `
    :host {
      display: inline-flex;
    }
    .status-pill {
      display: inline-flex;
      align-items: center;
      gap: var(--space-xs);
      padding: 0.2rem 0.65rem;
      border-radius: var(--radius-full);
      font: var(--text-label-sm);
      white-space: nowrap;
    }
    .status-pill-icon {
      display: inline-flex;
    }
    .status-pill--success {
      background: var(--color-success-container);
      color: var(--color-on-success-container);
    }
    .status-pill--warning {
      background: var(--color-warning-container);
      color: var(--color-on-warning-container);
    }
    .status-pill--error {
      background: var(--color-error-container);
      color: var(--color-on-error-container);
    }
    .status-pill--info {
      background: var(--color-primary-container);
      color: var(--color-on-primary-container);
    }
    .status-pill--neutral {
      background: var(--color-surface-container);
      color: var(--color-on-surface-variant);
    }
  `,
})
export class StatusPillComponent {
  readonly labelKey = input.required<string>();
  readonly tone = input.required<PillTone>();
  readonly icon = input<IconName | null>(null);

  protected readonly pillClass = computed(() => `status-pill status-pill--${this.tone()}`);
  protected readonly iconName = computed(() => this.icon() ?? TONE_ICONS[this.tone()]);
}
