import { TestBed } from '@angular/core/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { describe, expect, it } from 'vitest';
import { DateBlockComponent, dateBlockParts, formatBnTime } from './date-block.component';

describe('dateBlockParts', () => {
  it('splits a date into a Bangla day number and short month name', () => {
    const parts = dateBlockParts('2026-11-20T10:00:00', 'bn');
    expect(parts.day).toBe('২০');
    expect(parts.month).toBe('নভে');
  });

  it('uses ASCII digits and a short month in English', () => {
    expect(dateBlockParts('2026-11-04T10:00:00', 'en')).toEqual({ day: '4', month: 'Nov' });
  });

  it('returns empty parts for an unreadable value', () => {
    expect(dateBlockParts('not a date', 'bn')).toEqual({ day: '', month: '' });
  });
});

describe('formatBnTime', () => {
  it('formats the clock time with Bangla digits', () => {
    expect(formatBnTime('2026-11-20T10:05:00', 'bn')).toContain('১০:০৫');
  });

  it('keeps ASCII digits in English', () => {
    expect(formatBnTime('2026-11-20T16:30:00', 'en')).toBe('4:30 PM');
  });

  it('returns an empty string for a missing value', () => {
    expect(formatBnTime(null, 'bn')).toBe('');
  });
});

describe('DateBlockComponent', () => {
  it('re-renders when the language changes', () => {
    TestBed.configureTestingModule({
      imports: [DateBlockComponent],
      providers: [provideTranslateService()],
    });
    const translate = TestBed.inject(TranslateService);
    translate.use('bn');
    const fixture = TestBed.createComponent(DateBlockComponent);
    fixture.componentRef.setInput('date', '2026-11-20T10:00:00');
    fixture.detectChanges();
    const el = fixture.nativeElement as HTMLElement;
    expect(el.textContent).toContain('২০');

    translate.use('en');
    fixture.detectChanges();
    expect(el.textContent).toContain('20');
    expect(el.textContent).toContain('Nov');
  });
});
