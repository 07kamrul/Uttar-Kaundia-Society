import { signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { afterEach, vi } from 'vitest';
import { LanguageService } from '../../../../core/services/language.service';
import { RoadmapSlidesComponent, buildSlides } from './roadmap-slides.component';
import { roadmapFixture } from './roadmap.fixtures.coverage';

function setup(lang: 'bn' | 'en' = 'en') {
  TestBed.configureTestingModule({
    imports: [RoadmapSlidesComponent],
    providers: [
      provideTranslateService(),
      { provide: LanguageService, useValue: { lang: signal(lang) } },
    ],
  });
  const fixture = TestBed.createComponent(RoadmapSlidesComponent);
  fixture.componentRef.setInput('roadmap', roadmapFixture());
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return { fixture, component: fixture.componentInstance, el };
}

function key(k: string) {
  document.dispatchEvent(new KeyboardEvent('keydown', { key: k, cancelable: true }));
}

function touch(el: HTMLElement, type: 'touchstart' | 'touchend', x: number) {
  const event = new Event(type) as Event & { changedTouches: { clientX: number }[] };
  Object.defineProperty(event, 'changedTouches', { value: [{ clientX: x }] });
  el.dispatchEvent(event);
}

afterEach(() => vi.restoreAllMocks());

describe('buildSlides', () => {
  it('adds an overview and paginates timeframes at six items per slide', () => {
    const slides = buildSlides(roadmapFixture());
    // overview + 2 pages (8 items) + 1 + 1 (empty timeframe still gets a slide)
    expect(slides.length).toBe(5);
    expect(slides[0].kind).toBe('overview');
  });
});

describe('RoadmapSlidesComponent', () => {
  it('renders the overview slide with every timeframe step and a dot per slide', () => {
    const { el } = setup();
    expect(el.querySelectorAll('.overview-step').length).toBe(3);
    expect(el.querySelectorAll('.deck-dot').length).toBe(5);
    expect(el.textContent).toContain('Phase 1');
  });

  it('renders a paginated timeframe slide with done, note and status details', () => {
    const { fixture, component, el } = setup();
    component.next();
    fixture.detectChanges();

    expect(el.querySelectorAll('.slide-item').length).toBe(6);
    expect(el.querySelector('.slide-item-note')).not.toBeNull();
    expect(el.querySelector('.slide-done small')).not.toBeNull();
    expect(el.textContent).toContain('1/2');
  });

  it('shows the empty message on a timeframe with no items', () => {
    const { fixture, el } = setup();
    key('End');
    fixture.detectChanges();
    expect(el.querySelector('.slide-empty')).not.toBeNull();
  });

  it('navigates with the keyboard and stays within bounds', () => {
    const { component } = setup('bn');
    key('ArrowLeft');
    expect(component.position()).toBe(0);
    key('ArrowRight');
    key('PageDown');
    key(' ');
    expect(component.position()).toBe(3);
    key('PageUp');
    expect(component.position()).toBe(2);
    key('End');
    key('ArrowRight');
    expect(component.position()).toBe(4);
    key('Home');
    expect(component.position()).toBe(0);
    key('x');
    expect(component.position()).toBe(0);
  });

  it('emits closed on Escape and on the close button', () => {
    const { component, el } = setup();
    const closed = vi.fn();
    component.closed.subscribe(closed);
    key('Escape');
    (el.querySelector('.deck-bar button') as HTMLButtonElement).click();
    expect(closed).toHaveBeenCalledTimes(2);
  });

  it('swipes left/right past the threshold and ignores short or unstarted swipes', () => {
    const { component, el } = setup();
    touch(el, 'touchend', 10);
    expect(component.position()).toBe(0);
    touch(el, 'touchstart', 300);
    touch(el, 'touchend', 100);
    expect(component.position()).toBe(1);
    touch(el, 'touchstart', 100);
    touch(el, 'touchend', 300);
    expect(component.position()).toBe(0);
    touch(el, 'touchstart', 100);
    touch(el, 'touchend', 120);
    expect(component.position()).toBe(0);
  });

  it('jumps via the dots and the prev/next buttons', () => {
    const { fixture, component, el } = setup();
    (el.querySelectorAll('.deck-dot')[2] as HTMLButtonElement).click();
    expect(component.position()).toBe(2);
    fixture.detectChanges();
    const navButtons = el.querySelectorAll('.deck-nav > button');
    (navButtons[0] as HTMLButtonElement).click();
    expect(component.position()).toBe(1);
    (navButtons[1] as HTMLButtonElement).click();
    fixture.detectChanges();
    expect(component.position()).toBe(2);
  });

  it('exits fullscreen and restores focus on destroy', () => {
    const opener = document.createElement('button');
    document.body.appendChild(opener);
    opener.focus();
    const exit = vi.fn(() => Promise.resolve());
    Object.defineProperty(document, 'fullscreenElement', { configurable: true, value: opener });
    Object.defineProperty(document, 'exitFullscreen', { configurable: true, value: exit });
    const { fixture } = setup();

    fixture.destroy();

    expect(exit).toHaveBeenCalled();
    expect(document.activeElement).toBe(opener);
    Object.defineProperty(document, 'fullscreenElement', { configurable: true, value: null });
    opener.remove();
  });
});
