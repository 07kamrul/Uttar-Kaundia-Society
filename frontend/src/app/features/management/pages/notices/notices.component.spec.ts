import { TestBed } from '@angular/core/testing';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import type { ConfigListItem } from '../../../../core/models/admin.model';
import type { Notice } from '../../../../core/models/content.model';
import { AdminService, type NoticeInput } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import { NoticesComponent } from './notices.component';

const notice = (overrides: Partial<Notice> = {}): Notice => ({
  id: 'n1',
  title: 'বিজ্ঞপ্তি',
  body: 'বিস্তারিত',
  categoryId: 'cat1',
  isPublished: true,
  isMembersOnly: false,
  publishAt: null,
  createdAt: '2026-01-01T00:00:00Z',
  updatedAt: '2026-01-01T00:00:00Z',
  ...overrides,
});

const category = (overrides: Partial<ConfigListItem> = {}): ConfigListItem => ({
  id: 'cat1',
  category: 'notice_category',
  value: 'general',
  label: 'সাধারণ',
  sortOrder: 1,
  isActive: true,
  ...overrides,
});

function render(permissions: string[] = ['manage_notices']) {
  const listNotices = vi.fn(() => of([notice()]));
  const listConfigListItems = vi.fn(() => of([category()]));
  const createNotice = vi.fn((_payload: NoticeInput) => of(notice({ id: 'new' })));
  const updateNotice = vi.fn(() => of(notice()));
  const deleteNotice = vi.fn(() => of(undefined));
  TestBed.configureTestingModule({
    imports: [NoticesComponent],
    providers: [
      provideTranslateService(),
      { provide: AuthService, useValue: { hasPermission: (k: string) => permissions.includes(k) } },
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
  const el = fixture.nativeElement as HTMLElement;
  return {
    fixture,
    el,
    listNotices,
    listConfigListItems,
    createNotice,
    updateNotice,
    deleteNotice,
  };
}

describe('NoticesComponent', () => {
  it('loads notices and keeps only the active categories', () => {
    const { fixture, el, listConfigListItems } = render();
    expect(fixture.componentRef.instance.notices.map((n) => n.id)).toEqual(['n1']);
    expect(fixture.componentRef.instance.loading).toBe(false);
    expect(fixture.componentRef.instance.categories.map((c) => c.id)).toEqual(['cat1']);
    expect(el.textContent).toContain('বিজ্ঞপ্তি');
    expect(listConfigListItems).toHaveBeenCalledWith('notice_category');
  });

  it('shows the load error when the list fails', () => {
    TestBed.configureTestingModule({
      imports: [NoticesComponent],
      providers: [
        provideTranslateService(),
        { provide: AuthService, useValue: { hasPermission: () => true } },
        {
          provide: AdminService,
          useValue: {
            listNotices: () => throwError(() => new Error('x')),
            listConfigListItems: () => throwError(() => new Error('x')),
          },
        },
      ],
    });
    const translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
    const fixture = TestBed.createComponent(NoticesComponent);
    fixture.detectChanges();
    expect(fixture.componentRef.instance.error).toBe(
      bn['admin']['notices']['errors']['loadFailed'],
    );
  });

  it('classifies draft, scheduled and published notices', () => {
    const { fixture } = render();
    const c = fixture.componentRef.instance;
    expect(c.statusOf(notice({ isPublished: false }))).toBe('draft');
    expect(c.statusOf(notice({ publishAt: '2999-01-01T00:00:00Z' }))).toBe('scheduled');
    expect(c.statusOf(notice({ publishAt: '2000-01-01T00:00:00Z' }))).toBe('published');
  });

  it('labels a category or falls back to a dash', () => {
    const { fixture } = render();
    const c = fixture.componentRef.instance;
    expect(c.categoryLabel('cat1')).toBe('সাধারণ');
    expect(c.categoryLabel(null)).toBe('—');
    expect(c.categoryLabel('nope')).toBe('—');
  });

  it('opens a blank create form with the permission', () => {
    const { fixture } = render();
    fixture.componentRef.instance.openCreate();
    expect(fixture.componentRef.instance.formOpen).toBe(true);
    expect(fixture.componentRef.instance.isFormValid).toBe(false);
  });

  it('fills the form from the notice being edited', () => {
    const { fixture } = render();
    fixture.componentRef.instance.edit(notice({ publishAt: '2030-01-02T08:30:00Z' }));
    const c = fixture.componentRef.instance;
    expect(c.editingId).toBe('n1');
    expect(c.formTitle).toBe('বিজ্ঞপ্তি');
    expect(c.formPublishDate).not.toBe('');
    expect(c.isFormValid).toBe(true);
    // Past publish dates are tolerated while editing an existing notice.
    c.formPublishDate = '2000-01-01';
    expect(c.isPublishAtInPast).toBe(false);
  });

  it('rejects scheduling a new notice in the past', () => {
    const { fixture } = render();
    const c = fixture.componentRef.instance;
    c.openCreate();
    expect(c.isPublishAtInPast).toBe(false);
    c.formPublishDate = '2000-01-01';
    expect(c.isPublishAtInPast).toBe(true);
    expect(c.isFormValid).toBe(false);
    c.formPublishDate = '2999-01-01';
    expect(c.isPublishAtInPast).toBe(false);
  });

  it('saves a new notice and closes the form', () => {
    const { fixture, createNotice } = render();
    const c = fixture.componentRef.instance;
    c.openCreate();
    c.formTitle = ' নতুন ঘোষণা ';
    c.formBody = ' শরীর ';
    c.formPublished = true;
    c.formPublishDate = '2030-05-01';
    c.save();
    expect(createNotice).toHaveBeenCalledTimes(1);
    const payload = createNotice.mock.calls[0]![0] as NoticeInput;
    expect(payload.title).toBe('নতুন ঘোষণা');
    expect(payload.body).toBe('শরীর');
    // toIso converts the local datetime to UTC, so only assert a real ISO stamp.
    expect(String(payload.publishAt)).toMatch(/^2030-0[45]-\d{2}T/);
    expect(c.formOpen).toBe(false);
  });

  it('updates the notice being edited', () => {
    const { fixture, updateNotice } = render();
    fixture.componentRef.instance.edit(notice());
    fixture.componentRef.instance.save();
    expect(updateNotice).toHaveBeenCalledWith(
      'n1',
      expect.objectContaining({ title: 'বিজ্ঞপ্তি' }),
    );
  });

  it('surfaces the backend detail message when saving fails', () => {
    const { fixture, createNotice } = render();
    createNotice.mockReturnValueOnce(throwError(() => ({ error: { detail: 'ভুল' } })) as never);
    const c = fixture.componentRef.instance;
    c.openCreate();
    c.formTitle = 't';
    c.formBody = 'b';
    c.save();
    expect(c.saveError).toBe('ভুল');
    expect(c.saving).toBe(false);
  });

  it('flips the published flag of a notice', () => {
    const { fixture, updateNotice } = render();
    const draft = notice({ id: 'n2', isPublished: false });
    fixture.componentRef.instance.notices = [draft];
    fixture.componentRef.instance.togglePublished(draft);
    expect(updateNotice).toHaveBeenCalledWith('n2', expect.objectContaining({ isPublished: true }));
    expect(fixture.componentRef.instance.togglingId).toBeNull();
  });

  it('deletes the confirmed notice and removes it from the list', () => {
    const { fixture, deleteNotice } = render();
    const c = fixture.componentRef.instance;
    c.askDelete(c.notices[0]!);
    expect(c.deleteTarget?.id).toBe('n1');
    c.confirmDelete();
    expect(deleteNotice).toHaveBeenCalledWith('n1');
    expect(c.notices).toEqual([]);
    expect(c.deleteTarget).toBeNull();
  });

  it('does nothing without the permission', () => {
    const { fixture, createNotice, deleteNotice } = render([]);
    const c = fixture.componentRef.instance;
    const row = notice();
    c.openCreate();
    c.save();
    c.askDelete(row);
    expect(createNotice).not.toHaveBeenCalled();
    expect(c.formOpen).toBe(false);
    expect(c.deleteTarget).toBeNull();
    // confirmDelete honours an already-set target even without the permission.
    c.deleteTarget = row;
    c.confirmDelete();
    expect(deleteNotice).toHaveBeenCalledWith('n1');
    expect(c.deleteTarget).toBeNull();
  });

  it('reloads with the chosen status filter', () => {
    const { fixture, listNotices } = render();
    fixture.componentRef.instance.setStatusFilter('draft');
    expect(listNotices).toHaveBeenLastCalledWith({ published: false, categoryId: undefined });
    fixture.componentRef.instance.categoryFilter = 'cat1';
    fixture.componentRef.instance.onCategoryFilter();
    expect(listNotices).toHaveBeenLastCalledWith({ published: false, categoryId: 'cat1' });
  });
});
