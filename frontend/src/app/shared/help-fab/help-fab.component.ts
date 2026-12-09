import { ChangeDetectionStrategy, Component, computed, inject, signal } from '@angular/core';
import { RouterLink } from '@angular/router';
import { TranslatePipe } from '@ngx-translate/core';
import { IconComponent } from '../icon/icon.component';
import { HelplineService } from '../../core/services/helpline.service';
import { describePhone } from '../phone/phone-format';

/**
 * Floating "সাহায্য দরকার?" button. It renders only while the society has set
 * a helpline number, and opens a small sheet: call, WhatsApp, help desk page.
 */
@Component({
  selector: 'app-help-fab',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe, RouterLink, IconComponent],
  host: { '(keydown.escape)': 'onEscape($event)' },
  template: `
    @if (helpline().enabled) {
      <button
        type="button"
        class="help-fab"
        data-testid="help-fab"
        [attr.aria-expanded]="open()"
        (click)="open.set(true)"
      >
        <app-icon name="phone" [size]="20" /> <span>{{ 'help.fab' | translate }}</span>
      </button>
      @if (open()) {
        <div class="help-backdrop" (click)="open.set(false)"></div>
        <div
          class="help-sheet"
          role="dialog"
          aria-modal="true"
          data-testid="help-sheet"
          [attr.aria-label]="'help.fab' | translate"
        >
          <div class="help-sheet-head">
            <h2>{{ 'help.fab' | translate }}</h2>
            <button
              type="button"
              class="help-close"
              data-testid="help-close"
              [attr.aria-label]="'member.pay.close' | translate"
              (click)="open.set(false)"
            >
              <app-icon name="close" [size]="20" />
            </button>
          </div>
          @if (helpline().hoursText; as hours) {
            <p class="help-hours">{{ hours }}</p>
          }
          @if (call()?.telHref; as telHref) {
            <a class="help-action" data-testid="help-call" [href]="telHref"
              ><app-icon name="phone" [size]="20" /> {{ 'help.call' | translate }}</a
            >
          }
          @if (whatsapp()?.whatsAppHref; as waHref) {
            <a
              class="help-action"
              data-testid="help-whatsapp"
              [href]="waHref"
              target="_blank"
              rel="noopener noreferrer"
              ><app-icon name="whatsapp" [size]="20" /> {{ 'help.whatsapp' | translate }}</a
            >
          }
          <a
            class="help-action help-action-secondary"
            data-testid="help-desk"
            routerLink="/emergency-help"
            (click)="open.set(false)"
          >
            <app-icon name="inbox" [size]="20" /> {{ 'help.desk' | translate }}
          </a>
        </div>
      }
    }
  `,
  styles: `
    /* Pill sits 16px above the 56px bottom bar on phones, bottom-right on desktop. */
    .help-fab {
      position: fixed;
      right: max(var(--space-md), env(safe-area-inset-right, 0px));
      bottom: calc(56px + var(--space-md) + env(safe-area-inset-bottom, 0px));
      z-index: 40;
      display: inline-flex;
      align-items: center;
      gap: var(--space-sm);
      min-height: var(--touch-target);
      padding: 0 var(--space-lg);
      border: 0;
      border-radius: var(--radius-full);
      cursor: pointer;
      background: var(--color-primary);
      color: var(--color-on-primary);
      font: var(--text-label-lg);
      font-weight: 700;
      box-shadow: var(--shadow-lg);
      transition: background-color var(--motion-state);
    }
    .help-fab:hover {
      background: var(--color-primary-hover);
    }
    @media (min-width: 960px) {
      .help-fab {
        bottom: var(--space-lg);
      }
    }
    .help-backdrop {
      position: fixed;
      inset: 0;
      z-index: 50;
      background: rgba(0, 0, 0, 0.4);
    }
    .help-sheet {
      position: fixed;
      left: 0;
      right: 0;
      bottom: 0;
      z-index: 51;
      display: flex;
      flex-direction: column;
      gap: var(--space-md);
      padding: var(--space-lg) var(--space-lg)
        calc(var(--space-lg) + env(safe-area-inset-bottom, 0px));
      background: var(--color-surface);
      border-radius: var(--radius-xl) var(--radius-xl) 0 0;
      max-width: 32rem;
      margin: 0 auto;
      box-shadow: var(--shadow-lg);
      max-height: 90dvh;
      overflow-y: auto;
      overscroll-behavior: contain;
      color: var(--color-on-surface);
      animation: help-sheet-in var(--motion-enter);
    }
    @keyframes help-sheet-in {
      from {
        transform: translateY(100%);
      }
      to {
        transform: translateY(0);
      }
    }
    .help-fab:focus-visible,
    .help-close:focus-visible,
    .help-action:focus-visible {
      outline: 3px solid var(--color-gold);
      outline-offset: 2px;
    }
    @media (max-width: 360px) {
      .help-fab {
        right: var(--space-sm);
        padding: 0 var(--space-md);
      }
    }
    .help-sheet-head {
      display: flex;
      align-items: center;
      justify-content: space-between;
    }
    .help-sheet-head h2 {
      margin: 0;
      font: var(--text-headline-sm);
    }
    .help-close {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      min-width: var(--touch-target);
      min-height: var(--touch-target);
      border: 0;
      border-radius: var(--radius-full);
      background: transparent;
      cursor: pointer;
      color: inherit;
    }
    .help-hours {
      margin: 0;
      font: var(--text-body-md);
      color: var(--color-on-surface-variant);
    }
    .help-action {
      display: flex;
      align-items: center;
      justify-content: center;
      gap: var(--space-sm);
      min-height: 56px;
      border-radius: var(--radius-md);
      background: var(--color-primary);
      color: var(--color-on-primary);
      font: var(--text-label-lg);
      font-weight: 700;
      text-decoration: none;
    }
    .help-action-secondary {
      background: transparent;
      color: var(--color-primary);
      border: 1.5px solid var(--color-primary);
    }
    @media (prefers-reduced-motion: reduce) {
      .help-sheet {
        animation: none;
      }
      .help-fab {
        transition: none;
      }
    }
  `,
})
export class HelpFabComponent {
  private readonly service = inject(HelplineService);
  readonly helpline = this.service.helpline;
  readonly open = signal(false);

  onEscape(event: Event): void {
    if (!this.open()) return;
    event.stopPropagation();
    this.open.set(false);
  }
  readonly call = computed(() => describePhone(this.helpline().phone));
  readonly whatsapp = computed(() => describePhone(this.helpline().whatsapp));

  constructor() {
    this.service.ensureLoaded();
  }
}
