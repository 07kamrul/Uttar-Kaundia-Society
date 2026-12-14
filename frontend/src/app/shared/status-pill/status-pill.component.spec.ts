import { Component, signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { describe, expect, it } from 'vitest';
import bn from '../../../../public/i18n/bn.json';
import { StatusPillComponent, type PillTone } from './status-pill.component';

@Component({
  imports: [StatusPillComponent],
  template: `<app-status-pill labelKey="common.retry" [tone]="tone()" />`,
})
class Host {
  readonly tone = signal<PillTone>('success');
}

function setup(tone: PillTone = 'success'): HTMLElement {
  TestBed.configureTestingModule({ imports: [Host], providers: [provideTranslateService()] });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const fixture = TestBed.createComponent(Host);
  fixture.componentInstance.tone.set(tone);
  fixture.detectChanges();
  return fixture.nativeElement as HTMLElement;
}

describe('StatusPillComponent', () => {
  it('renders the translated label', () => {
    expect(setup().querySelector('.status-pill')?.textContent).toContain('আবার চেষ্টা করুন');
  });

  it.each<PillTone>(['success', 'warning', 'error', 'info', 'neutral'])(
    'applies the %s tone class',
    (tone) => {
      expect(setup(tone).querySelector(`.status-pill--${tone}`)).not.toBeNull();
    },
  );

  it('never signals status by colour alone: a decorative icon accompanies the text', () => {
    const icon = setup('error').querySelector('.status-pill app-icon');
    expect(icon).not.toBeNull();
    expect(icon?.closest('[aria-hidden="true"]')).not.toBeNull();
  });
});
