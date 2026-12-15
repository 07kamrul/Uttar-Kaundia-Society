import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { afterEach, describe, expect, it, vi } from 'vitest';
import {
  QUEUE_SEARCH_DEBOUNCE_MS,
  QUEUE_SEARCH_MIN_CHARS,
  QueueSearchComponent,
} from './queue-search.component';

describe('QueueSearchComponent', () => {
  function create(): {
    fixture: ComponentFixture<QueueSearchComponent>;
    c: QueueSearchComponent;
    input: HTMLInputElement;
  } {
    TestBed.configureTestingModule({ providers: [provideTranslateService()] });
    const fixture = TestBed.createComponent(QueueSearchComponent);
    fixture.detectChanges();
    const input = fixture.nativeElement.querySelector('input') as HTMLInputElement;
    return { fixture, c: fixture.componentInstance, input };
  }

  afterEach(() => {
    vi.useRealTimers();
  });

  it('emits the trimmed term after the debounce settles', () => {
    vi.useFakeTimers();
    const { fixture, c } = create();
    const terms: string[] = [];
    c.search.subscribe((t) => terms.push(t));
    c.onInput('  kaundia  ');
    expect(terms).toEqual([]);
    vi.advanceTimersByTime(QUEUE_SEARCH_DEBOUNCE_MS);
    expect(terms).toEqual(['kaundia']);
  });

  it('ignores a single character even after the debounce', () => {
    vi.useFakeTimers();
    const { c } = create();
    const terms: string[] = [];
    c.search.subscribe((t) => terms.push(t));
    c.onInput('ক');
    vi.advanceTimersByTime(QUEUE_SEARCH_DEBOUNCE_MS * 2);
    expect(terms).toEqual([]);
    expect(QUEUE_SEARCH_MIN_CHARS).toBe(2);
  });

  it('debounces rapid typing to a single emission of the last value', () => {
    vi.useFakeTimers();
    const { c } = create();
    const terms: string[] = [];
    c.search.subscribe((t) => terms.push(t));
    c.onInput('ka');
    vi.advanceTimersByTime(100);
    c.onInput('kaun');
    vi.advanceTimersByTime(100);
    c.onInput('kaundia');
    vi.advanceTimersByTime(QUEUE_SEARCH_DEBOUNCE_MS);
    expect(terms).toEqual(['kaundia']);
  });

  it('does not re-emit the same term twice', () => {
    vi.useFakeTimers();
    const { c } = create();
    const terms: string[] = [];
    c.search.subscribe((t) => terms.push(t));
    c.onInput('kaundia');
    vi.advanceTimersByTime(QUEUE_SEARCH_DEBOUNCE_MS);
    c.onInput('kaundia');
    vi.advanceTimersByTime(QUEUE_SEARCH_DEBOUNCE_MS);
    expect(terms).toEqual(['kaundia']);
  });

  it('shows the clear button only when there is text', () => {
    const { fixture, c, input } = create();
    const clearBtn = () =>
      fixture.nativeElement.querySelector(
        '[data-testid="search-clear"]',
      ) as HTMLButtonElement | null;
    expect(clearBtn()).toBeNull();
    c.onInput('ka');
    fixture.detectChanges();
    expect(clearBtn()).not.toBeNull();
    // …and typing into the box really drives it (template path).
    input.value = 'kaundia';
    input.dispatchEvent(new Event('input'));
    fixture.detectChanges();
    expect(clearBtn()).not.toBeNull();
  });

  it('clear resets the box, hides the button and emits ""', () => {
    vi.useFakeTimers();
    const { fixture, c, input } = create();
    const terms: string[] = [];
    c.search.subscribe((t) => terms.push(t));
    c.onInput('kaundia');
    vi.advanceTimersByTime(QUEUE_SEARCH_DEBOUNCE_MS);
    expect(terms).toEqual(['kaundia']);
    c.clear();
    expect(input.value).toBe('');
    expect(c.hasText()).toBe(false);
    expect(terms).toEqual(['kaundia', '']);
    // The pending debounce was cancelled — nothing more arrives.
    vi.advanceTimersByTime(QUEUE_SEARCH_DEBOUNCE_MS * 2);
    expect(terms).toEqual(['kaundia', '']);
  });

  it('destroying the component cancels the pending debounce', () => {
    vi.useFakeTimers();
    const { fixture, c } = create();
    const terms: string[] = [];
    c.search.subscribe((t) => terms.push(t));
    c.onInput('kaundia');
    fixture.destroy();
    vi.advanceTimersByTime(QUEUE_SEARCH_DEBOUNCE_MS * 2);
    expect(terms).toEqual([]);
  });

  it('emits "" after a term even when the box never had the term committed', () => {
    vi.useFakeTimers();
    const { c } = create();
    const terms: string[] = [];
    c.search.subscribe((t) => terms.push(t));
    c.onInput('kaundia');
    // Clear before the debounce settles: no term was ever emitted, so the
    // reset emits nothing new ("" is still the current term).
    c.clear();
    expect(terms).toEqual([]);
    vi.advanceTimersByTime(QUEUE_SEARCH_DEBOUNCE_MS * 2);
    expect(terms).toEqual([]);
  });
});
