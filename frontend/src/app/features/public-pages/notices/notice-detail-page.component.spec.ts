import { TestBed } from '@angular/core/testing';
import { ActivatedRoute, convertToParamMap, provideRouter, type ParamMap } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { BehaviorSubject, of } from 'rxjs';
import { afterEach, describe, expect, it, vi } from 'vitest';
import bn from '../../../../../public/i18n/bn.json';
import { ConfigListService } from '../../../core/services/config-list.service';
import { ContentService } from '../../../core/services/content.service';
import type { Notice } from '../../../core/models/content.model';
import { NoticeDetailPageComponent } from './notice-detail-page.component';

function notice(id: string, title: string): Notice {
  return {
    id,
    title,
    body: `${title} body`,
    categoryId: null,
    isPublished: true,
    isMembersOnly: false,
    publishAt: '2026-11-12T10:00:00+00:00',
    createdAt: '2026-11-01T00:00:00+00:00',
    updatedAt: '2026-11-01T00:00:00+00:00',
  };
}

const ROWS = ['1', '2', '3', '4', '5'].map((id) => notice(id, `Notice ${id}`));

function setup(id: string) {
  const params = new BehaviorSubject<ParamMap>(convertToParamMap({ id }));
  TestBed.configureTestingModule({
    imports: [NoticeDetailPageComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: ActivatedRoute, useValue: { paramMap: params.asObservable() } },
      { provide: ContentService, useValue: { listNotices: () => of(ROWS) } },
      { provide: ConfigListService, useValue: { getItems: () => of([]) } },
    ],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const fixture = TestBed.createComponent(NoticeDetailPageComponent);
  fixture.detectChanges();
  return { fixture, el: fixture.nativeElement as HTMLElement, params };
}

function stubClipboard(writeText: (text: string) => Promise<void>): void {
  Object.defineProperty(navigator, 'clipboard', { value: { writeText }, configurable: true });
}

describe('NoticeDetailPageComponent', () => {
  afterEach(() => {
    Reflect.deleteProperty(navigator, 'clipboard');
  });

  it('renders the notice title and body', () => {
    const { el } = setup('2');
    expect(el.querySelector('h1')?.textContent).toContain('Notice 2');
    expect(el.textContent).toContain('Notice 2 body');
  });

  it('shows the not-found state for an unknown id', () => {
    const { el } = setup('99');
    expect(el.textContent).toContain(bn.notices.notFound);
  });

  it('lists up to three other notices under "more notices", never the current one', () => {
    const { el } = setup('2');
    const more = [...el.querySelectorAll('[data-testid="more-notices"] a')].map((a) =>
      a.textContent?.trim(),
    );
    expect(more).toHaveLength(3);
    expect(more.join(' ')).not.toContain('Notice 2');
  });

  it('follows route changes without reloading the component', () => {
    const { fixture, el, params } = setup('2');
    params.next(convertToParamMap({ id: '4' }));
    fixture.detectChanges();
    expect(el.querySelector('h1')?.textContent).toContain('Notice 4');
  });

  it('copies the page link and confirms it', async () => {
    const writeText = vi.fn(() => Promise.resolve());
    stubClipboard(writeText);
    const { fixture, el } = setup('2');

    el.querySelector<HTMLButtonElement>('[data-testid="copy-link"]')!.click();
    await fixture.whenStable();
    fixture.detectChanges();

    expect(writeText).toHaveBeenCalledWith(window.location.href);
    expect(el.querySelector('[role="status"]')?.textContent).toContain(bn.notices.linkCopied);
  });

  it('tells the user when the link could not be copied', async () => {
    stubClipboard(() => Promise.reject(new Error('denied')));
    const { fixture, el } = setup('2');

    el.querySelector<HTMLButtonElement>('[data-testid="copy-link"]')!.click();
    await fixture.whenStable();
    fixture.detectChanges();

    expect(el.querySelector('[role="status"]')?.textContent).toContain(bn.notices.copyFailed);
  });
});
