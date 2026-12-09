import { Injectable, computed, signal } from '@angular/core';

/** localStorage key holding the user's text-size choice ('sm', 'lg' or '0'). */
export const TEXT_SIZE_KEY = 'krmf_text_size';

/** ছোট / মাঝারি / বড়. Medium is the browser's own 16 px base. */
export type TextSize = 'sm' | 'md' | 'lg';

const STORED_VALUE: Record<TextSize, string> = { sm: 'sm', md: '0', lg: 'lg' };

/**
 * Text size (Batch 7 ui_a11y_v2, three steps since the profile redesign).
 * Small adds `html.text-sm`, large adds `html.text-lg`; the root font size
 * changes so every rem-based size scales with it.
 */
@Injectable({ providedIn: 'root' })
export class TextSizeService {
  private readonly state = signal<TextSize>(this.readStored());

  readonly size = this.state.asReadonly();
  readonly large = computed(() => this.state() === 'lg');

  constructor() {
    this.apply();
  }

  setSize(size: TextSize): void {
    this.state.set(size);
    try {
      localStorage.setItem(TEXT_SIZE_KEY, STORED_VALUE[size]);
    } catch {
      // localStorage unavailable (private mode) — the choice just won't persist.
    }
    this.apply();
  }

  /** Legacy one-step switch: large ↔ medium. */
  toggle(): void {
    this.setSize(this.state() === 'lg' ? 'md' : 'lg');
  }

  private apply(): void {
    const classes = document.documentElement.classList;
    classes.toggle('text-sm', this.state() === 'sm');
    classes.toggle('text-lg', this.state() === 'lg');
  }

  private readStored(): TextSize {
    try {
      const stored = localStorage.getItem(TEXT_SIZE_KEY);
      return stored === 'lg' || stored === 'sm' ? stored : 'md';
    } catch {
      return 'md';
    }
  }
}
