import { ChangeDetectorRef } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import type { ConfigListItem } from '../../../../core/models/admin.model';
import type { Notice } from '../../../../core/models/content.model';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import { NoticesComponent } from './notices.component';

const notice = (overrides: Partial<Notice> = {}): Notice => ({
  id: 'n1',
  title: 'বিজ্ঞপ্তি',
  body: 'বিস্তারিত',
  categoryId: 'cat1',
  isPublished: true,
  isMembersOnly: true,
  publishAt: '2020-01-01T00:00:00Z',
  createdAt: '2026-01-01T00:00:00Z',
  updatedAt: '2026-01-01T00:00:00Z',
  ...overrides,
});

const category: ConfigListItem = {
  id: 'cat1',
  category: 'notice_category',
  value: 'general',
  label: 'সাধারণ',
  sortOrder: 1,
  isActive: true,
};

const ROWS = [
  notice(),
  notice({ id: 'n2', isPublished: false, isMembersOnly: false, publishAt: null, categoryId: null }),
  notice({ id: 'n3', publishAt: '2999-01-01T00:00:00Z' }),
];

interface SetupOptions {
  rows?: Notice[];
  listFails?: boolean;
  categoriesFail?: boolean;
}

function setup(options: SetupOptions = {}) {
  const listNotices = vi.fn(() =>
    options.listFails ? throwError(() => new Error('x')) : of(options.rows ?? ROWS),
  );
  const listConfigListItems = vi.fn(() =>
    options.categoriesFail ? throwError(() => new Error('x')) : of([category]),
  );
  const createNotice = vi.fn(() => of(notice()));
  const updateNotice = vi.fn(() => of(notice()));
  const deleteNotice = vi.fn(() => of(undefined));
  TestBed.configureTestingModule({
    imports: [NoticesComponent],
    providers: [
      provideTranslateService(),
      { provide: AuthService, useValue: { hasPermission: () => true } },
      {
        provide: AdminService,
        useValue: { listNotices, listConfigListItems, createNotice, updateNotice, deleteNotice },
      },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(NoticesComponent);
  fixture.detectChanges();
  return { fixture, listNotices, createNotice, updateNotice, deleteNotice };
}

function refresh(fixture: ComponentFixture<NoticesComponent>): void {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

const el = (fixture: ComponentFixture<NoticesComponent>) => fixture.nativeElement as HTMLElement;

describe('NoticesComponent template coverage', () => {
  it('renders table rows and stacked cards for published, draft and scheduled notices', () => {
    const { fixture } = setup();
    expect(el(fixture).querySelectorAll('tbody tr').length).toBe(3);
    expect(el(fixture).querySelectorAll('.stacked-card').length).toBe(3);
    expect(el(fixture).querySelectorAll('.status-members-only').length).toBe(4);
  });

  it('renders the loading skeleton while loading', () => {
    const { fixture } = setup();
    fixture.componentInstance.loading = true;
    refresh(fixture);
    expect(el(fixture).querySelector('app-section-loader')).not.toBeNull();
  });

  it('renders the error state and retries from the retry button', () => {
    const { fixture, listNotices } = setup({ listFails: true });
    expect(el(fixture).querySelector('[role="alert"]')).not.toBeNull();
    (el(fixture).querySelector('.empty-state button') as HTMLButtonElement).click();
    expect(listNotices).toHaveBeenCalledTimes(2);
  });

  it('renders empty states whose create-first buttons open the form', () => {
    const { fixture } = setup({ rows: [], categoriesFail: true });
    const buttons = el(fixture).querySelectorAll<HTMLButtonElement>('.empty-state button');
    expect(buttons.length).toBe(2);
    buttons.forEach((b) => b.click());
    refresh(fixture);
    expect(el(fixture).querySelector('.form-card')).not.toBeNull();
  });

  it('filters via chips and the category select', () => {
    const { fixture, listNotices } = setup();
    el(fixture).querySelectorAll<HTMLButtonElement>('.filter-chip')[2].click();
    const select = el(fixture).querySelector('.filter-select') as HTMLSelectElement;
    select.value = 'cat1';
    select.dispatchEvent(new Event('change'));
    expect(listNotices).toHaveBeenCalledTimes(3);
  });

  it('shows the past publish-at error, then saves a valid new notice', () => {
    const { fixture, createNotice } = setup();
    (el(fixture).querySelector('app-page-header button') as HTMLButtonElement).click();
    refresh(fixture);
    expect(el(fixture).querySelector('.field-hint')).not.toBeNull();

    const c = fixture.componentInstance;
    c.formTitle = 'T';
    c.formBody = 'B';
    c.formPublishDate = '2000-01-01';
    refresh(fixture);
    expect(el(fixture).querySelector('.field-error')).not.toBeNull();

    c.formPublishDate = '';
    refresh(fixture);
    (el(fixture).querySelector('.form-actions .btn-primary') as HTMLButtonElement).click();
    expect(createNotice).toHaveBeenCalled();
  });

  it('shows saving label and save error in edit mode, then cancels', () => {
    const { fixture } = setup();
    const c = fixture.componentInstance;
    c.edit(ROWS[0]);
    c.saving = true;
    c.saveError = 'bad';
    refresh(fixture);
    expect(el(fixture).querySelector('.form-card [role="alert"]')?.textContent).toContain('bad');
    (el(fixture).querySelector('.form-actions .btn-secondary') as HTMLButtonElement).click();
    refresh(fixture);
    expect(el(fixture).querySelector('.form-card')).toBeNull();
  });

  it('wires picker valueChange outputs to form fields', () => {
    const { fixture } = setup();
    fixture.componentInstance.openCreate();
    refresh(fixture);
    fixture.debugElement
      .query((d) => d.name === 'app-date-picker')
      .triggerEventHandler('valueChange', '2999-02-01');
    fixture.debugElement
      .query((d) => d.name === 'app-time-picker')
      .triggerEventHandler('valueChange', '09:30');
    expect(fixture.componentInstance.formPublishDate).toBe('2999-02-01');
    expect(fixture.componentInstance.formPublishTime).toBe('09:30');
  });

  it('row action buttons edit, toggle and delete; modal confirm and cancel work', () => {
    const { fixture, updateNotice, deleteNotice } = setup();
    el(fixture)
      .querySelectorAll<HTMLButtonElement>('.row-actions button, .stacked-card-actions button')
      .forEach((b) => b.click());
    expect(updateNotice).toHaveBeenCalled();
    refresh(fixture);
    const modal = fixture.debugElement.query((d) => d.name === 'app-confirm-modal');
    modal.triggerEventHandler('cancel', undefined);
    expect(fixture.componentInstance.deleteTarget).toBeNull();
    fixture.componentInstance.askDelete(ROWS[0]);
    refresh(fixture);
    modal.triggerEventHandler('confirm', undefined);
    expect(deleteNotice).toHaveBeenCalledWith('n1');
  });
});
