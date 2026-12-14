import { Component, signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { describe, expect, it } from 'vitest';
import bn from '../../../../public/i18n/bn.json';
import { PageHeaderComponent } from './page-header.component';

@Component({
  imports: [PageHeaderComponent],
  template: `<app-page-header [titleKey]="titleKey()" [subtitleKey]="subtitleKey()">
    <button actions type="button" class="projected-action">x</button>
  </app-page-header>`,
})
class Host {
  readonly titleKey = signal('common.retry');
  readonly subtitleKey = signal<string | null>(null);
}

function setup(subtitleKey: string | null = null): HTMLElement {
  TestBed.configureTestingModule({ imports: [Host], providers: [provideTranslateService()] });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const fixture = TestBed.createComponent(Host);
  fixture.componentInstance.subtitleKey.set(subtitleKey);
  fixture.detectChanges();
  return fixture.nativeElement as HTMLElement;
}

describe('PageHeaderComponent', () => {
  it('renders the translated title as the page h1', () => {
    const el = setup();
    expect(el.querySelector('h1.page-header-title')?.textContent).toContain('আবার চেষ্টা করুন');
  });

  it('omits the subtitle when none is given', () => {
    expect(setup().querySelector('.page-header-subtitle')).toBeNull();
  });

  it('renders the subtitle when given', () => {
    const el = setup('common.retry');
    expect(el.querySelector('.page-header-subtitle')?.textContent).toContain('আবার চেষ্টা করুন');
  });

  it('projects action content into the actions slot', () => {
    const el = setup();
    expect(el.querySelector('.page-header-actions .projected-action')).not.toBeNull();
  });
});
