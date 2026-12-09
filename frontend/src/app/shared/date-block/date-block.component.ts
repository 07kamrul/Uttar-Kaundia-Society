import { formatDate } from '@angular/common';
import { ChangeDetectionStrategy, Component, computed, inject, input } from '@angular/core';
import { TranslateService } from '@ngx-translate/core';
import { type BnDateInput, type BnLang, toBanglaDigits } from '../pipes/bn-format';

export interface DateBlockParts {
  day: string;
  month: string;
}

const EMPTY_PARTS: DateBlockParts = { day: '', month: '' };

function localeOf(lang: BnLang): string {
  return lang === 'bn' ? 'bn' : 'en-US';
}

function localize(text: string, lang: BnLang): string {
  return lang === 'bn' ? toBanglaDigits(text) : text;
}

/** `{ day: '২০', month: 'নভেম্বর' }` / `{ day: '20', month: 'Nov' }`; empty parts when unreadable. */
export function dateBlockParts(value: BnDateInput, lang: BnLang): DateBlockParts {
  if (value === null || value === undefined || value === '') return EMPTY_PARTS;
  try {
    return {
      day: localize(formatDate(value, 'd', localeOf(lang)), lang),
      month: formatDate(value, 'MMM', localeOf(lang)),
    };
  } catch {
    return EMPTY_PARTS;
  }
}

/** Clock time of an instant: `১০:০৫ AM` / `10:05 AM`; '' when missing or unreadable. */
export function formatBnTime(value: BnDateInput, lang: BnLang): string {
  if (value === null || value === undefined || value === '') return '';
  try {
    return localize(formatDate(value, 'h:mm a', localeOf(lang)), lang);
  } catch {
    return '';
  }
}

/**
 * Calendar-style date block (big day number over the month) used on event
 * cards. Follows the in-app language toggle.
 */
@Component({
  selector: 'app-date-block',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <span class="date-block" [class.is-muted]="muted()">
      <span class="date-block-day">{{ parts().day }}</span>
      <span class="date-block-month">{{ parts().month }}</span>
    </span>
  `,
  styles: `
    :host {
      display: inline-flex;
      flex-shrink: 0;
    }
    .date-block {
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      min-width: 4rem;
      padding: var(--space-sm);
      border-radius: var(--radius-md);
      background: var(--color-primary-container);
      color: var(--color-on-primary-container);
      text-align: center;
    }
    .date-block.is-muted {
      background: var(--color-background);
      color: var(--color-on-surface-variant);
      border: 1px solid var(--color-outline);
    }
    .date-block-day {
      font: var(--text-headline-md);
      font-variant-numeric: tabular-nums;
    }
    .date-block-month {
      font: var(--text-label-sm);
    }
  `,
})
export class DateBlockComponent {
  readonly date = input.required<string>();
  /** Past events use a quieter block. */
  readonly muted = input(false);

  private readonly translate = inject(TranslateService);

  protected readonly parts = computed(() =>
    dateBlockParts(this.date(), this.translate.currentLang() === 'en' ? 'en' : 'bn'),
  );
}
