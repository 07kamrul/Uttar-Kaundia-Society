import { Component, signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { describe, expect, it } from 'vitest';
import bn from '../../../../public/i18n/bn.json';
import { StatTileComponent, type StatTone } from './stat-tile.component';

@Component({
  imports: [StatTileComponent],
  template: `<app-stat-tile
    labelKey="common.retry"
    [value]="value()"
    [tone]="tone()"
    [hintKey]="hintKey()"
  />`,
})
class Host {
  readonly value = signal<string | number>('৳ ৬০০');
  readonly tone = signal<StatTone>('neutral');
  readonly hintKey = signal<string | null>(null);
}

function setup(
  patch: Partial<{ value: string | number; tone: StatTone; hintKey: string | null }> = {},
) {
  TestBed.configureTestingModule({ imports: [Host], providers: [provideTranslateService()] });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const fixture = TestBed.createComponent(Host);
  const host = fixture.componentInstance;
  if (patch.value !== undefined) host.value.set(patch.value);
  if (patch.tone !== undefined) host.tone.set(patch.tone);
  if (patch.hintKey !== undefined) host.hintKey.set(patch.hintKey);
  fixture.detectChanges();
  return fixture.nativeElement as HTMLElement;
}

describe('StatTileComponent', () => {
  it('renders label and value', () => {
    const el = setup();
    expect(el.querySelector('.stat-tile-label')?.textContent).toContain('আবার চেষ্টা করুন');
    expect(el.querySelector('.stat-tile-value')?.textContent?.trim()).toBe('৳ ৬০০');
  });

  it('renders numeric values', () => {
    expect(setup({ value: 42 }).querySelector('.stat-tile-value')?.textContent?.trim()).toBe('42');
  });

  it('applies the tone modifier class', () => {
    expect(
      setup({ tone: 'warning' }).querySelector('.stat-tile.stat-tile--warning'),
    ).not.toBeNull();
  });

  it('omits the hint when none is given', () => {
    expect(setup().querySelector('.stat-tile-hint')).toBeNull();
  });

  it('shows the hint when given', () => {
    expect(setup({ hintKey: 'common.retry' }).querySelector('.stat-tile-hint')).not.toBeNull();
  });
});
