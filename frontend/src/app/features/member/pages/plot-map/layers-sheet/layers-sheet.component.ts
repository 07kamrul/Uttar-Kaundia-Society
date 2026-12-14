import { DOCUMENT } from '@angular/common';
import {
  AfterViewInit,
  ChangeDetectionStrategy,
  Component,
  ElementRef,
  OnDestroy,
  inject,
  input,
  output,
  viewChild,
} from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';
import { IconComponent } from '../../../../../shared/icon/icon.component';
import type { PlotMapMode } from '../plot-map.constants';

/** Popover position (px, relative to the map area) under its trigger button. */
export interface LayersAnchor {
  readonly top: number;
  readonly left: number;
}

/**
 * "আরও লেয়ার" sheet (map_wizard): one place for the map view (segmented
 * আমার জমি / সরকারি মৌজা ম্যাপ) and the RS lines / snapping / satellite
 * switches. Bottom sheet on phones, popover on tablet and desktop. Focus is
 * trapped while open and returns to the "আরও লেয়ার" button on close.
 */
@Component({
  selector: 'app-layers-sheet',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe, IconComponent],
  host: { '(document:keydown.escape)': 'closed.emit()' },
  template: `
    <div class="sheet-backdrop" (click)="closed.emit()"></div>
    <section
      #sheetEl
      class="layers-sheet"
      [class.anchored]="anchor() !== null"
      [style.--anchor-top.px]="anchor()?.top"
      [style.--anchor-left.px]="anchor()?.left"
      role="dialog"
      data-testid="layers-sheet"
      [attr.aria-label]="'member.plotMap.wizard.layers.title' | translate"
      (keydown.tab)="trapFocus($event)"
    >
      <header class="sheet-head">
        <h2 class="sheet-title">{{ 'member.plotMap.wizard.layers.title' | translate }}</h2>
        <button
          type="button"
          class="sheet-close"
          data-testid="layers-close"
          (click)="closed.emit()"
          [attr.aria-label]="'common.close' | translate"
        >
          <app-icon name="close" [size]="16" />
        </button>
      </header>

      <h3 class="group-title">{{ 'member.plotMap.wizard.layers.typeTitle' | translate }}</h3>
      <div
        class="segmented"
        role="radiogroup"
        [attr.aria-label]="'member.plotMap.wizard.layers.typeTitle' | translate"
      >
        <button
          type="button"
          role="radio"
          class="segment"
          data-testid="layer-mode-mine"
          [attr.aria-checked]="mode() === 'boundaries'"
          (click)="modeChange.emit('boundaries')"
        >
          {{ 'member.plotMap.wizard.layers.mine' | translate }}
        </button>
        <button
          type="button"
          role="radio"
          class="segment"
          data-testid="layer-mode-bds"
          [attr.aria-checked]="mode() === 'bds'"
          (click)="modeChange.emit('bds')"
        >
          {{ 'member.plotMap.wizard.layers.bds' | translate }}
        </button>
      </div>

      <h3 class="group-title">{{ 'member.plotMap.wizard.layers.extraTitle' | translate }}</h3>
      <div
        class="rows"
        role="group"
        [attr.aria-label]="'member.plotMap.wizard.layers.extraTitle' | translate"
      >
        <button
          type="button"
          role="switch"
          class="row"
          data-testid="layer-rs"
          [attr.aria-checked]="rs()"
          (click)="rsToggle.emit()"
        >
          <span class="row-text">{{ 'member.plotMap.wizard.layers.rs' | translate }}</span>
          <span class="switch" aria-hidden="true"><span class="knob"></span></span>
        </button>
        <button
          type="button"
          role="switch"
          class="row"
          data-testid="layer-snap"
          [attr.aria-checked]="snap()"
          [disabled]="!rs()"
          (click)="snapToggle.emit()"
        >
          <span class="row-text">
            {{ 'member.plotMap.wizard.layers.snap' | translate }}
            @if (!rs()) {
              <span class="row-hint">{{
                'member.plotMap.wizard.layers.snapHint' | translate
              }}</span>
            }
          </span>
          <span class="switch" aria-hidden="true"><span class="knob"></span></span>
        </button>
        @if (showSatellite()) {
          <button
            type="button"
            role="switch"
            class="row"
            data-testid="layer-satellite"
            [attr.aria-checked]="satellite()"
            (click)="satelliteToggle.emit()"
          >
            <span class="row-text">{{ 'member.plotMap.wizard.layers.satellite' | translate }}</span>
            <span class="switch" aria-hidden="true"><span class="knob"></span></span>
          </button>
        }
      </div>
    </section>
  `,
  styles: `
    :host {
      position: absolute;
      inset: 0;
      z-index: 1100;
      display: block;
      pointer-events: none;
    }

    .sheet-backdrop {
      position: absolute;
      inset: 0;
      background: color-mix(in srgb, var(--color-inverse-surface) 40%, transparent);
      pointer-events: auto;
    }

    /* Phones: bottom sheet. Tablet/desktop: popover docked under the top bar
       on the right, so the map stays visible. */
    .layers-sheet {
      position: absolute;
      left: 0;
      right: 0;
      bottom: 0;
      max-height: min(70%, 26rem);
      overflow-y: auto;
      overscroll-behavior: contain;
      background: var(--color-surface);
      color: var(--color-on-surface);
      border: 1px solid var(--color-outline);
      border-radius: var(--radius-xl) var(--radius-xl) 0 0;
      padding: var(--space-lg);
      padding-bottom: calc(var(--space-lg) + env(safe-area-inset-bottom, 0px));
      box-shadow: var(--shadow-lg);
      pointer-events: auto;
      animation: sheet-up var(--motion-enter);
    }

    @keyframes sheet-up {
      from {
        opacity: 0;
        transform: translateY(12px);
      }
      to {
        opacity: 1;
        transform: none;
      }
    }

    /* Tablet/desktop: a light dropdown under the "আরও লেয়ার" button — no
       dimming, the map stays visible and usable around it. */
    @media (min-width: 768px) {
      .sheet-backdrop {
        background: transparent;
      }

      .layers-sheet {
        left: auto;
        right: 0.75rem;
        bottom: auto;
        top: 4.6rem;
        width: 22rem;
        max-height: calc(100% - 5.5rem);
        padding: var(--space-md);
        border-radius: var(--radius-lg);
        transform-origin: top right;
        animation: sheet-down var(--motion-enter);
      }

      .layers-sheet.anchored {
        right: auto;
        top: var(--anchor-top);
        left: var(--anchor-left);
        max-height: calc(100% - var(--anchor-top) - 0.75rem);
      }
    }

    @keyframes sheet-down {
      from {
        opacity: 0;
        transform: translateY(-6px);
      }
      to {
        opacity: 1;
        transform: none;
      }
    }

    @media (prefers-reduced-motion: reduce) {
      .layers-sheet {
        animation: none;
      }
    }

    .sheet-head {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 0.5rem;
      margin-bottom: 0.5rem;
    }

    .sheet-title {
      margin: 0;
      font: var(--text-headline-sm);
    }

    .sheet-close {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      min-width: var(--touch-target);
      min-height: var(--touch-target);
      border: 1px solid var(--color-outline);
      background: var(--color-surface);
      color: var(--color-on-surface-variant);
      border-radius: var(--radius-full);
      cursor: pointer;
    }

    .sheet-close:hover {
      background: var(--color-outline);
    }

    .group-title {
      margin: var(--space-md) 0 var(--space-sm);
      font: var(--text-label-sm);
      color: var(--color-on-surface-variant);
    }

    /* v3: two side-by-side choice cards rather than a pill track. */
    .segmented {
      display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: var(--space-sm);
    }

    .segment {
      flex: 1;
      min-height: var(--touch-target);
      padding: 0.4rem 0.6rem;
      font: var(--text-label-lg);
      text-align: center;
      color: var(--color-on-surface-variant);
      background: var(--color-surface-container-low);
      border: 1px solid var(--color-outline);
      border-radius: var(--radius-md);
      cursor: pointer;
      transition: background var(--motion-state);
    }

    .segment[aria-checked='true'] {
      border-color: var(--color-primary);
      background: var(--color-primary);
      color: var(--color-on-primary);
    }

    .segment:focus-visible,
    .row:focus-visible,
    .sheet-close:focus-visible {
      outline: 3px solid var(--color-gold);
      outline-offset: 2px;
    }

    .rows {
      display: flex;
      flex-direction: column;
      gap: var(--space-sm);
    }

    .row {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 0.75rem;
      width: 100%;
      min-height: 48px;
      padding: var(--space-sm) 0.875rem;
      font: var(--text-label-lg);
      text-align: start;
      color: inherit;
      background: var(--color-surface);
      border: 1px solid var(--color-outline);
      border-radius: var(--radius-md);
      cursor: pointer;
    }

    .row[aria-checked='true'] {
      border-color: var(--color-primary);
      background: var(--color-primary-container);
    }

    .row:disabled {
      opacity: 0.55;
      cursor: not-allowed;
    }

    .row-text {
      flex: 1;
      display: flex;
      flex-direction: column;
      gap: 0.1rem;
    }

    .row-hint {
      font: var(--text-label-sm);
      color: var(--color-on-surface-variant);
    }

    /* CSS switch (state also lives on aria-checked, so it stays testable). */
    .switch {
      flex-shrink: 0;
      width: 2.4rem;
      height: 1.35rem;
      border-radius: 999px;
      background: var(--color-outline);
      position: relative;
      transition: background var(--motion-state);
    }

    .row[aria-checked='true'] .switch {
      background: var(--color-primary);
    }

    .knob {
      position: absolute;
      top: 0.15rem;
      inset-inline-start: 0.15rem;
      width: 1.05rem;
      height: 1.05rem;
      border-radius: 50%;
      background: var(--color-surface);
      box-shadow: var(--shadow-sm);
      transition: inset-inline-start var(--motion-state);
    }

    .row[aria-checked='true'] .knob {
      inset-inline-start: calc(2.4rem - 1.05rem - 0.15rem);
    }
  `,
})
export class LayersSheetComponent implements AfterViewInit, OnDestroy {
  readonly mode = input.required<PlotMapMode>();
  readonly rs = input(false);
  readonly snap = input(false);
  readonly satellite = input(false);
  readonly showSatellite = input(true);
  readonly anchor = input<LayersAnchor | null>(null);

  readonly modeChange = output<PlotMapMode>();
  readonly rsToggle = output<void>();
  readonly snapToggle = output<void>();
  readonly satelliteToggle = output<void>();
  readonly closed = output<void>();

  private readonly sheet = viewChild.required<ElementRef<HTMLElement>>('sheetEl');
  private readonly document = inject<Document>(DOCUMENT);

  ngAfterViewInit(): void {
    const first = this.sheet().nativeElement.querySelector<HTMLElement>('button');
    first?.focus({ preventScroll: true });
  }

  ngOnDestroy(): void {
    // The sheet goes away with this component, so focus returns to the opener.
    this.document
      .querySelector<HTMLElement>('[data-testid="layers-open"]')
      ?.focus({ preventScroll: true });
  }

  /** Keeps Tab inside the dialog while it is open. */
  trapFocus(event: Event): void {
    const keyEvent = event as KeyboardEvent;
    const focusable = [
      ...this.sheet().nativeElement.querySelectorAll<HTMLElement>('button:not([disabled])'),
    ];
    if (focusable.length === 0) return;
    const first = focusable[0];
    const last = focusable[focusable.length - 1];
    const active = this.document.activeElement;
    if (keyEvent.shiftKey && active === first) {
      keyEvent.preventDefault();
      last.focus();
    } else if (!keyEvent.shiftKey && active === last) {
      keyEvent.preventDefault();
      first.focus();
    }
  }
}
