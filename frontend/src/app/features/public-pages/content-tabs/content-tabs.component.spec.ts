import { Component } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { describe, expect, it } from 'vitest';
import bn from '../../../../../public/i18n/bn.json';
import { ContentTabsComponent, type ContentTab } from './content-tabs.component';

@Component({ standalone: true, template: '' })
class StubPage {}

function setup(active: ContentTab) {
  TestBed.configureTestingModule({
    imports: [ContentTabsComponent],
    providers: [
      provideRouter([
        { path: 'notices', component: StubPage },
        { path: 'events', component: StubPage },
      ]),
      provideTranslateService(),
    ],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const fixture = TestBed.createComponent(ContentTabsComponent);
  fixture.componentRef.setInput('active', active);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  const links = [...el.querySelectorAll<HTMLAnchorElement>('nav a')];
  return { fixture, el, links };
}

describe('ContentTabsComponent', () => {
  it('renders the heading and both tab links', () => {
    const { el, links } = setup('notices');
    expect(el.querySelector('h1')?.textContent).toContain(bn.contentHub.title);
    expect(links.map((a) => a.getAttribute('href'))).toEqual(['/notices', '/events']);
    expect(links[0]!.textContent).toContain(bn.nav.notices);
    expect(links[1]!.textContent).toContain(bn.nav.events);
  });

  it('labels the nav for assistive tech', () => {
    const { el } = setup('notices');
    expect(el.querySelector('[data-testid="content-tabs"]')?.getAttribute('aria-label')).toBe(
      bn.contentHub.tabsLabel,
    );
  });

  it('marks only the notices tab as current when active is notices', () => {
    const { links } = setup('notices');
    expect(links[0]!.getAttribute('aria-current')).toBe('page');
    expect(links[0]!.classList.contains('is-active')).toBe(true);
    expect(links[1]!.hasAttribute('aria-current')).toBe(false);
    expect(links[1]!.classList.contains('is-active')).toBe(false);
  });

  it('marks only the events tab as current when active is events', () => {
    const { links } = setup('events');
    expect(links[1]!.getAttribute('aria-current')).toBe('page');
    expect(links[1]!.classList.contains('is-active')).toBe(true);
    expect(links[0]!.hasAttribute('aria-current')).toBe(false);
  });

  it('updates the current tab when the input changes', () => {
    const { fixture, links } = setup('notices');
    fixture.componentRef.setInput('active', 'events');
    fixture.detectChanges();
    expect(links[0]!.hasAttribute('aria-current')).toBe(false);
    expect(links[1]!.getAttribute('aria-current')).toBe('page');
  });
});
