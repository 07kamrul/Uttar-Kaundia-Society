import { Component } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { ActivatedRoute, convertToParamMap, provideRouter, Router } from '@angular/router';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import { NoticesComponent } from '../notices/notices.component';
import { EventsComponent } from '../events/events.component';
import { NoticesEventsComponent } from './notices-events.component';

@Component({ selector: 'app-notices', template: 'NOTICES' })
class NoticesStub {}
@Component({ selector: 'app-events', template: 'EVENTS' })
class EventsStub {}

function render(tab?: string) {
  const navigate = vi.fn(() => Promise.resolve(true));
  const queryParamMap = convertToParamMap(tab ? { tab } : {});
  TestBed.configureTestingModule({
    imports: [NoticesEventsComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: Router, useValue: { navigate } },
      {
        provide: ActivatedRoute,
        useValue: { snapshot: { queryParamMap }, queryParamMap: of(queryParamMap) },
      },
    ],
  });
  TestBed.overrideComponent(NoticesEventsComponent, {
    remove: { imports: [NoticesComponent, EventsComponent] },
    add: { imports: [NoticesStub, EventsStub] },
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(NoticesEventsComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return { fixture, el, navigate };
}

describe('NoticesEventsComponent', () => {
  it('hosts notices by default and switches to events from ?tab=events', () => {
    const { el } = render();
    expect(el.textContent).toContain('নোটিশ ও অনুষ্ঠান');
    expect(el.textContent).toContain('NOTICES');

    TestBed.resetTestingModule();
    const events = render('events');
    expect(events.el.textContent).toContain('EVENTS');
    expect(events.fixture.componentRef.instance.active()).toBe('events');
  });

  it('navigates with the merged tab query param', () => {
    const { fixture, el, navigate } = render();
    expect(fixture.componentRef.instance.active()).toBe('notices');
    fixture.componentRef.instance.select('events');
    expect(navigate).toHaveBeenCalledWith(
      [],
      expect.objectContaining({ queryParams: { tab: 'events' }, queryParamsHandling: 'merge' }),
    );
    expect(el.textContent).toContain('NOTICES');
  });
});
