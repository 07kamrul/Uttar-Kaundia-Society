import { ChangeDetectionStrategy, Component, computed, input } from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';
import { IconComponent, type IconName } from '../icon/icon.component';

export type StatTone = 'neutral' | 'primary' | 'success' | 'warning' | 'error';

/** stitch v3 KPI tile: label, a large tabular figure, optional hint and icon. */
@Component({
  selector: 'app-stat-tile',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe, IconComponent],
  template: `
    <div [class]="tileClass()">
      <div class="stat-tile-head">
        <span class="stat-tile-label">{{ labelKey() | translate }}</span>
        @if (icon(); as name) {
          <span class="stat-tile-icon" aria-hidden="true"><app-icon [name]="name" [size]="20" /></span>
        }
      </div>
      <span class="stat-tile-value">{{ value() }}</span>
      @if (hintKey(); as hint) {
        <span class="stat-tile-hint">{{ hint | translate }}</span>
      }
    </div>
  `,
  styles: `
    :host {
      display: block;
    }
    .stat-tile {
      display: flex;
      flex-direction: column;
      gap: var(--space-sm);
      height: 100%;
      padding: 1.25rem;
      background: var(--color-surface);
      border: 1px solid var(--color-outline);
      border-radius: var(--radius-lg);
      box-shadow: var(--shadow-card);
    }
    .stat-tile-head {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: var(--space-sm);
    }
    .stat-tile-label {
      font: var(--text-label-lg);
      color: var(--color-on-surface-variant);
    }
    .stat-tile-icon {
      display: inline-flex;
      padding: 0.4rem;
      border-radius: var(--radius-md);
      background: var(--color-surface-container-low);
      color: var(--color-primary);
    }
    .stat-tile-value {
      font: var(--text-kpi-lg);
      font-variant-numeric: tabular-nums;
      color: var(--color-on-surface);
      overflow-wrap: anywhere;
    }
    .stat-tile-hint {
      font: var(--text-label-sm);
      color: var(--color-on-surface-variant);
    }
    .stat-tile--primary .stat-tile-value {
      color: var(--color-primary);
    }
    .stat-tile--success .stat-tile-value {
      color: var(--color-success);
    }
    .stat-tile--warning .stat-tile-value {
      color: var(--color-warning);
    }
    .stat-tile--error .stat-tile-value {
      color: var(--color-error);
    }
  `,
})
export class StatTileComponent {
  readonly labelKey = input.required<string>();
  readonly value = input.required<string | number>();
  readonly hintKey = input<string | null>(null);
  readonly tone = input<StatTone>('neutral');
  readonly icon = input<IconName | null>(null);

  protected readonly tileClass = computed(() => `stat-tile stat-tile--${this.tone()}`);
}
