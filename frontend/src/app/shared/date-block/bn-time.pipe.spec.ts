import { TestBed } from '@angular/core/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { beforeEach, describe, expect, it } from 'vitest';
import { BnTimePipe } from './bn-time.pipe';

const ISO = '2026-11-20T16:30:00';

function setup(lang: 'bn' | 'en') {
  TestBed.configureTestingModule({ providers: [provideTranslateService(), BnTimePipe] });
  const translate = TestBed.inject(TranslateService);
  translate.use(lang);
  return { translate, pipe: TestBed.inject(BnTimePipe) };
}

describe('BnTimePipe', () => {
  beforeEach(() => {
    TestBed.resetTestingModule();
  });

  it('formats the clock time in English', () => {
    expect(setup('en').pipe.transform(ISO)).toBe('4:30 PM');
  });

  it('formats with Bangla digits when the language is bn', () => {
    expect(setup('bn').pipe.transform(ISO)).toContain('৪:৩০');
  });

  it('returns an empty string for null, undefined and unreadable values', () => {
    const { pipe } = setup('en');
    expect(pipe.transform(null)).toBe('');
    expect(pipe.transform(undefined)).toBe('');
    expect(pipe.transform('not a date')).toBe('');
  });

  it('memoises: same input reference and language returns the cached result', () => {
    const { pipe } = setup('en');
    const when = new Date(2026, 10, 20, 16, 30);
    expect(pipe.transform(when)).toBe('4:30 PM');
    // Same reference mutated in place: a cache hit keeps the stale text.
    when.setHours(9, 15);
    expect(pipe.transform(when)).toBe('4:30 PM');
    // A new reference is a cache miss.
    expect(pipe.transform(new Date(2026, 10, 20, 9, 15))).toBe('9:15 AM');
  });

  it('recomputes when the input changes', () => {
    const { pipe } = setup('en');
    expect(pipe.transform('2026-11-20T10:05:00')).toBe('10:05 AM');
    expect(pipe.transform('2026-11-20T16:30:00')).toBe('4:30 PM');
  });

  it('re-evaluates on language switch', () => {
    const { pipe, translate } = setup('en');
    const en = pipe.transform(ISO);
    translate.use('bn');
    const bn = pipe.transform(ISO);
    expect(en).toBe('4:30 PM');
    expect(bn).not.toBe(en);
    expect(bn).toContain('৪:৩০');
    translate.use('en');
    expect(pipe.transform(ISO)).toBe('4:30 PM');
  });

  it('treats any non-en language as bn', () => {
    const { pipe, translate } = setup('en');
    translate.use('fr');
    expect(pipe.transform(ISO)).toContain('৪:৩০');
  });
});
