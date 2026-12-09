import { ChangeDetectionStrategy, Component, computed, input } from '@angular/core';
import { RouterLink } from '@angular/router';
import { TranslatePipe } from '@ngx-translate/core';
import type { EventItem } from '../../../core/models/content.model';
import { DateBlockComponent } from '../../../shared/date-block/date-block.component';
import { BnTimePipe } from '../../../shared/date-block/bn-time.pipe';
import { IconComponent } from '../../../shared/icon/icon.component';

/** How many upcoming events the sidebar lists. */
const SIDEBAR_LIMIT = 3;

/** "আসন্ন অনুষ্ঠান" sidebar card: the next few events from an already-loaded feed. */
@Component({
  selector: 'app-upcoming-events',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [RouterLink, TranslatePipe, DateBlockComponent, BnTimePipe, IconComponent],
  template: `
    <section class="upcoming" data-testid="upcoming-events" aria-labelledby="upcoming-events-title">
      <h2 id="upcoming-events-title" class="upcoming-title">
        {{ 'home.landing.upcomingEvents' | translate }}
      </h2>
      @for (event of upcoming(); track event.id) {
        <a class="upcoming-row" [routerLink]="['/events', event.id]">
          <app-date-block [date]="event.startAt" />
          <span class="upcoming-text">
            <span class="upcoming-name">{{ event.title }}</span>
            <span class="upcoming-meta">
              {{ event.startAt | bnTime }}
              @if (event.location) {
                · {{ event.location }}
              }
            </span>
          </span>
        </a>
      } @empty {
        <p class="upcoming-empty">{{ 'events.noUpcoming' | translate }}</p>
      }
      <a class="upcoming-all" routerLink="/events">
        {{ 'home.landing.allEvents' | translate }}
        <app-icon name="chevron-right" [size]="18" />
      </a>
    </section>
  `,
  styles: `
    :host {
      display: block;
    }
    .upcoming {
      display: flex;
      flex-direction: column;
      gap: var(--space-sm);
      padding: var(--space-lg);
      background: var(--color-surface);
      border: 1px solid var(--color-outline);
      border-radius: var(--radius-lg);
      box-shadow: var(--shadow-card);
    }
    .upcoming-title {
      margin: 0 0 var(--space-xs);
      font: var(--text-headline-sm);
      color: var(--color-on-surface);
    }
    .upcoming-row {
      display: flex;
      align-items: center;
      gap: var(--space-md);
      min-height: var(--touch-target);
      padding: var(--space-sm) 0;
      border-top: 1px solid var(--color-outline);
      color: inherit;
      text-decoration: none;
    }
    .upcoming-row:hover .upcoming-name {
      color: var(--color-primary);
    }
    .upcoming-row:focus-visible,
    .upcoming-all:focus-visible {
      outline: 2px solid var(--color-primary);
      outline-offset: 2px;
      border-radius: var(--radius-sm);
    }
    .upcoming-text {
      display: flex;
      flex-direction: column;
      min-width: 0;
    }
    .upcoming-name {
      font: var(--text-label-lg);
      color: var(--color-on-surface);
      overflow-wrap: anywhere;
    }
    .upcoming-meta {
      font: var(--text-label-sm);
      color: var(--color-on-surface-variant);
      overflow-wrap: anywhere;
    }
    .upcoming-empty {
      margin: 0;
      font: var(--text-body-md);
      color: var(--color-on-surface-variant);
    }
    .upcoming-all {
      display: inline-flex;
      align-items: center;
      gap: var(--space-xs);
      min-height: var(--touch-target);
      font: var(--text-label-lg);
      color: var(--color-primary);
      text-decoration: none;
    }
  `,
})
export class UpcomingEventsComponent {
  readonly events = input<readonly EventItem[]>([]);

  protected readonly upcoming = computed(() => {
    const now = Date.now();
    return this.events()
      .filter((row) => new Date(row.startAt).getTime() >= now)
      .slice(0, SIDEBAR_LIMIT);
  });
}
