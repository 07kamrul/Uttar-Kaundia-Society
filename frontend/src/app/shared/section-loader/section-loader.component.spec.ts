import { ComponentFixture, TestBed } from '@angular/core/testing';
import { vi } from 'vitest';
import { provideTranslateService } from '@ngx-translate/core';
import { LoaderService } from '../../core/services/loader.service';
import { SectionLoaderComponent } from './section-loader.component';

describe('SectionLoaderComponent', () => {
  function create(): {
    fixture: ComponentFixture<SectionLoaderComponent>;
    loader: LoaderService;
    el: HTMLElement;
  } {
    TestBed.configureTestingModule({ providers: [provideTranslateService()] });
    const fixture = TestBed.createComponent(SectionLoaderComponent);
    const loader = TestBed.inject(LoaderService);
    fixture.detectChanges();
    return { fixture, loader, el: fixture.nativeElement as HTMLElement };
  }

  it('renders the default rows variant with count skeleton rows', () => {
    const { el } = create();
    expect(el.querySelector('.section-loader')).not.toBeNull();
    expect(el.querySelectorAll('.skeleton-row').length).toBe(4);
  });

  it('honours the count input', () => {
    TestBed.configureTestingModule({ providers: [provideTranslateService()] });
    const fixture = TestBed.createComponent(SectionLoaderComponent);
    fixture.componentRef.setInput('count', 7);
    fixture.detectChanges();
    expect(fixture.nativeElement.querySelectorAll('.skeleton-row').length).toBe(7);
  });

  it('renders card skeletons for the cards variant', () => {
    TestBed.configureTestingModule({ providers: [provideTranslateService()] });
    const fixture = TestBed.createComponent(SectionLoaderComponent);
    fixture.componentRef.setInput('variant', 'cards');
    fixture.detectChanges();
    const el = fixture.nativeElement as HTMLElement;
    expect(el.querySelectorAll('.sl-card').length).toBe(4);
    expect(el.querySelectorAll('.skeleton-row').length).toBe(0);
    expect(el.querySelector('.section-loader')!.getAttribute('data-variant')).toBe('cards');
  });

  it('renders field skeletons for the form variant', () => {
    TestBed.configureTestingModule({ providers: [provideTranslateService()] });
    const fixture = TestBed.createComponent(SectionLoaderComponent);
    fixture.componentRef.setInput('variant', 'form');
    fixture.componentRef.setInput('count', 2);
    fixture.detectChanges();
    expect(fixture.nativeElement.querySelectorAll('.sl-field').length).toBe(2);
  });

  it('shows the still-working note only while the loader has been slow', () => {
    vi.useFakeTimers();
    try {
      TestBed.configureTestingModule({ providers: [provideTranslateService()] });
      const fixture = TestBed.createComponent(SectionLoaderComponent);
      fixture.detectChanges();
      const el = fixture.nativeElement as HTMLElement;
      const loader = TestBed.inject(LoaderService);
      expect(el.querySelector('.sl-slow')).toBeNull();
      const end = loader.begin('bar');
      vi.advanceTimersByTime(LoaderService.SLOW_AFTER_MS + 50);
      fixture.detectChanges();
      expect(el.querySelector('.sl-slow')).not.toBeNull();
      end();
      vi.advanceTimersByTime(LoaderService.MIN_VISIBLE_MS + 50);
      fixture.detectChanges();
      expect(el.querySelector('.sl-slow')).toBeNull();
    } finally {
      vi.useRealTimers();
    }
  });
});
