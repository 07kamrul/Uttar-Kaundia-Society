import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import type { ConfigListItem } from '../../../../core/models/admin.model';
import type { EventItem } from '../../../../core/models/content.model';
import { AdminService, type EventInput } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import { EventsComponent } from './events.component';

const event = (overrides: Partial<EventItem> = {}): EventItem => ({
  id: 'ev1',
  title: 'বার্ষিক সভা',
  description: null,
  location: null,
  categoryId: 'cat1',
  startAt: '2030-03-01T10:00:00Z',
  endAt: '2030-03-01T12:00:00Z',
  isPublished: true,
  isMembersOnly: false,
  createdAt: '2026-01-01T00:00:00Z',
  updatedAt: '2026-01-01T00:00:00Z',
  ...overrides,
});

const category = (overrides: Partial<ConfigListItem> = {}): ConfigListItem => ({
  id: 'cat1',
  category: 'event_category',
  value: 'meeting',
  label: 'সভা',
  sortOrder: 1,
  isActive: true,
  ...overrides,
});

function render(permissions: string[] = ['manage_notices']) {
  const listEvents = vi.fn(() => of([event()]));
  const listConfigListItems = vi.fn(() =>
    of([category(), category({ id: 'cat2', isActive: false })]),
  );
  const createEvent = vi.fn((_payload: EventInput) => of(event({ id: 'new' })));
  const updateEvent = vi.fn(() => of(event()));
  const deleteEvent = vi.fn(() => of(undefined));
  TestBed.configureTestingModule({
    imports: [EventsComponent],
    providers: [
      provideTranslateService(),
      { provide: AuthService, useValue: { hasPermission: (k: string) => permissions.includes(k) } },
      {
        provide: AdminService,
        useValue: { listEvents, listConfigListItems, createEvent, updateEvent, deleteEvent },
      },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(EventsComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return { fixture, el, listEvents, listConfigListItems, createEvent, updateEvent, deleteEvent };
}

describe('EventsComponent', () => {
  it('loads events and keeps only the active categories', () => {
    const { fixture, el, listConfigListItems } = render();
    expect(fixture.componentRef.instance.events.map((e) => e.id)).toEqual(['ev1']);
    expect(fixture.componentRef.instance.loading).toBe(false);
    expect(fixture.componentRef.instance.categories.map((c) => c.id)).toEqual(['cat1']);
    expect(el.textContent).toContain('বার্ষিক সভা');
    expect(listConfigListItems).toHaveBeenCalledWith('event_category');
  });

  it('shows the load error when the list fails', () => {
    TestBed.configureTestingModule({
      imports: [EventsComponent],
      providers: [
        provideTranslateService(),
        { provide: AuthService, useValue: { hasPermission: () => true } },
        {
          provide: AdminService,
          useValue: {
            listEvents: () => throwError(() => new Error('x')),
            listConfigListItems: () => throwError(() => new Error('x')),
          },
        },
      ],
    });
    const translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
    const fixture = TestBed.createComponent(EventsComponent);
    fixture.detectChanges();
    expect(fixture.componentRef.instance.error).toBe(bn['admin']['events']['errors']['loadFailed']);
    expect((fixture.nativeElement as HTMLElement).textContent).toContain(
      bn['admin']['events']['errors']['loadFailed'] as string,
    );
  });

  it('opens a blank create form with the permission', () => {
    const { fixture } = render();
    fixture.componentRef.instance.openCreate();
    expect(fixture.componentRef.instance.formOpen).toBe(true);
    expect(fixture.componentRef.instance.editingId).toBeNull();
    expect(fixture.componentRef.instance.isFormValid).toBe(false);
  });

  it('fills the form from the event being edited', () => {
    const { fixture } = render();
    fixture.componentRef.instance.edit(event());
    expect(fixture.componentRef.instance.editingId).toBe('ev1');
    expect(fixture.componentRef.instance.formTitle).toBe('বার্ষিক সভা');
    expect(fixture.componentRef.instance.formCategoryId).toBe('cat1');
    expect(fixture.componentRef.instance.formStartDate).not.toBe('');
    expect(fixture.componentRef.instance.isFormValid).toBe(true);
  });

  it('flags an end that is not after the start', () => {
    const { fixture } = render();
    const c = fixture.componentRef.instance;
    c.formStartDate = '2030-03-01';
    c.formStartTime = '10:00';
    c.formEndDate = '2030-03-01';
    c.formEndTime = '09:00';
    expect(c.isEndBeforeStart).toBe(true);
    expect(c.isFormValid).toBe(false);
    c.formEndTime = '11:00';
    expect(c.isEndBeforeStart).toBe(false);
  });

  it('labels a category or falls back to a dash', () => {
    const { fixture } = render();
    const c = fixture.componentRef.instance;
    expect(c.categoryLabel('cat1')).toBe('সভা');
    expect(c.categoryLabel('missing')).toBe('—');
    expect(c.categoryLabel(null)).toBe('—');
  });

  it('saves a new event and refreshes silently', () => {
    const { fixture, createEvent } = render();
    const c = fixture.componentRef.instance;
    c.openCreate();
    c.formTitle = '  ঈদ জামাত  ';
    c.formStartDate = '2030-04-10';
    c.formStartTime = '09:30';
    c.formPublished = true;
    c.save();
    expect(createEvent).toHaveBeenCalledTimes(1);
    const payload = createEvent.mock.calls[0]![0] as EventInput;
    expect(payload.title).toBe('ঈদ জামাত');
    expect(payload.startAt).toContain('2030-04-10');
    expect(payload.isPublished).toBe(true);
    expect(c.formOpen).toBe(false);
  });

  it('updates the event being edited', () => {
    const { fixture, updateEvent } = render();
    const c = fixture.componentRef.instance;
    c.edit(event());
    c.save();
    expect(updateEvent).toHaveBeenCalledWith(
      'ev1',
      expect.objectContaining({ title: 'বার্ষিক সভা' }),
    );
    expect(c.editingId).toBeNull();
  });

  it('surfaces the backend detail message when saving fails', () => {
    const { fixture, createEvent } = render();
    createEvent.mockReturnValueOnce(
      throwError(() => ({ error: { detail: 'অনুষ্ঠান দুইবার' } })) as never,
    );
    const c = fixture.componentRef.instance;
    c.openCreate();
    c.formTitle = 'x';
    c.formStartDate = '2030-04-10';
    c.save();
    expect(c.saveError).toBe('অনুষ্ঠান দুইবার');
    expect(c.saving).toBe(false);
    expect(c.formOpen).toBe(true);
  });

  it('flips the published flag of an event', () => {
    const { fixture, updateEvent } = render();
    const draft = event({ id: 'ev2', isPublished: false });
    fixture.componentRef.instance.events = [draft];
    fixture.componentRef.instance.togglePublished(draft);
    expect(updateEvent).toHaveBeenCalledWith('ev2', expect.objectContaining({ isPublished: true }));
    expect(fixture.componentRef.instance.togglingId).toBeNull();
  });

  it('deletes the confirmed event and removes it from the list', () => {
    const { fixture, deleteEvent } = render();
    const c = fixture.componentRef.instance;
    c.askDelete(c.events[0]!);
    expect(c.deleteTarget?.id).toBe('ev1');
    c.confirmDelete();
    expect(deleteEvent).toHaveBeenCalledWith('ev1');
    expect(c.events.map((e) => e.id)).toEqual([]);
    expect(c.deleteTarget).toBeNull();
    expect(c.deleting).toBe(false);
  });

  it('does nothing without the permission', () => {
    const { fixture, createEvent, updateEvent, deleteEvent } = render([]);
    const c = fixture.componentRef.instance;
    const row = event();
    c.save();
    c.togglePublished(row);
    c.askDelete(row);
    expect(createEvent).not.toHaveBeenCalled();
    expect(updateEvent).not.toHaveBeenCalled();
    expect(c.deleteTarget).toBeNull();
    // confirmDelete honours an already-set target even without the permission.
    c.deleteTarget = row;
    c.confirmDelete();
    expect(deleteEvent).toHaveBeenCalledWith('ev1');
    expect(c.deleteTarget).toBeNull();
  });

  it('reloads with the chosen status filter', () => {
    const { fixture, listEvents } = render();
    fixture.componentRef.instance.setStatusFilter('published');
    expect(listEvents).toHaveBeenLastCalledWith({ published: true, categoryId: undefined });
    fixture.componentRef.instance.statusFilter = 'draft';
    fixture.componentRef.instance.load();
    expect(listEvents).toHaveBeenLastCalledWith({ published: false, categoryId: undefined });
  });
});
