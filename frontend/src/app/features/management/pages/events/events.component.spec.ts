import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { vi } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import type { ConfigListItem } from '../../../../core/models/admin.model';
import type { EventItem } from '../../../../core/models/content.model';
import type { EventInput } from '../../../../core/services/admin.service';
import { EventsComponent } from './events.component';

const activeCategory: ConfigListItem = {
  id: '7',
  category: 'event_category',
  value: 'agm',
  label: 'AGM',
  sortOrder: 1,
  isActive: true,
};

const inactiveCategory: ConfigListItem = { ...activeCategory, id: '8', isActive: false };

function makeEvent(overrides: Partial<EventItem> = {}): EventItem {
  return {
    id: '3',
    title: 'Annual General Meeting',
    description: 'Held at the society office.',
    location: 'Society office',
    categoryId: '7',
    startAt: '2026-05-05T10:00:00+06:00',
    endAt: '2026-05-05T12:00:00+06:00',
    isPublished: true,
    isMembersOnly: false,
    createdAt: '2026-04-01T06:00:00+00:00',
    updatedAt: '2026-04-01T06:00:00+00:00',
    ...overrides,
  };
}

describe('EventsComponent', () => {
  function setup(options: { canManage?: boolean } = {}) {
    const canManage = options.canManage ?? true;
    const listEvents = vi.fn(() => of([makeEvent()]));
    const listConfigListItems = vi.fn(() => of([activeCategory, inactiveCategory]));
    const createEvent = vi.fn((_payload: EventInput) => of(makeEvent()));
    const updateEvent = vi.fn((_id: string, _payload: EventInput) => of(makeEvent()));
    const deleteEvent = vi.fn(() => of(undefined));

    TestBed.configureTestingModule({
      imports: [EventsComponent],
      providers: [
        provideRouter([]),
        provideTranslateService(),
        {
          provide: AdminService,
          useValue: { listEvents, listConfigListItems, createEvent, updateEvent, deleteEvent },
        },
        {
          provide: AuthService,
          useValue: { hasPermission: (key: string) => canManage && key === 'manage_notices' },
        },
      ],
    });

    const fixture = TestBed.createComponent(EventsComponent);
    fixture.detectChanges();
    return {
      fixture,
      listEvents,
      listConfigListItems,
      createEvent,
      updateEvent,
      deleteEvent,
    };
  }

  it('loads the event list and keeps only active categories on init', () => {
    const { fixture, listEvents, listConfigListItems } = setup();
    expect(listEvents).toHaveBeenCalledWith({ published: undefined, categoryId: undefined });
    expect(fixture.componentInstance.events.length).toBe(1);
    expect(fixture.componentInstance.loading).toBe(false);
    expect(listConfigListItems).toHaveBeenCalledWith('event_category');
    expect(fixture.componentInstance.categories).toEqual([activeCategory]);
  });

  it('shows a translated error and clears loading when the list fails', () => {
    const listEvents = vi.fn(() => throwError(() => new Error('boom')));
    const listConfigListItems = vi.fn(() => of([]));
    TestBed.configureTestingModule({
      imports: [EventsComponent],
      providers: [
        provideRouter([]),
        provideTranslateService(),
        { provide: AdminService, useValue: { listEvents, listConfigListItems } },
        { provide: AuthService, useValue: { hasPermission: () => true } },
      ],
    });
    const fixture = TestBed.createComponent(EventsComponent);
    fixture.detectChanges();
    expect(fixture.componentInstance.error).toBe('admin.events.errors.loadFailed');
    expect(fixture.componentInstance.loading).toBe(false);
  });

  it('reloads with the status filter passed to the API', () => {
    const { fixture, listEvents } = setup();
    listEvents.mockClear();

    fixture.componentInstance.setStatusFilter('draft');
    expect(listEvents).toHaveBeenLastCalledWith({ published: false, categoryId: undefined });

    fixture.componentInstance.setStatusFilter('published');
    expect(listEvents).toHaveBeenLastCalledWith({ published: true, categoryId: undefined });
  });

  it('reloads with the category filter passed to the API', () => {
    const { fixture, listEvents } = setup();
    listEvents.mockClear();

    fixture.componentInstance.categoryFilter = '7';
    fixture.componentInstance.onCategoryFilter();
    expect(listEvents).toHaveBeenLastCalledWith({ published: undefined, categoryId: '7' });
  });

  it('resolves a category label or an em dash when unknown', () => {
    const { fixture } = setup();
    expect(fixture.componentInstance.categoryLabel('7')).toBe('AGM');
    expect(fixture.componentInstance.categoryLabel('99')).toBe('—');
    expect(fixture.componentInstance.categoryLabel(null)).toBe('—');
  });

  describe('form validity', () => {
    function fillValidForm(fixture: ReturnType<typeof setup>['fixture']): void {
      fixture.componentInstance.openCreate();
      fixture.componentInstance.formTitle = 'AGM';
      fixture.componentInstance.formStartDate = '2026-05-05';
      fixture.componentInstance.formStartTime = '10:00';
    }

    it('is valid with a title, a start date and an end after the start', () => {
      const { fixture } = setup();
      fillValidForm(fixture);
      fixture.componentInstance.formEndDate = '2026-05-05';
      fixture.componentInstance.formEndTime = '11:00';
      expect(fixture.componentInstance.isFormValid).toBe(true);
    });

    it('is invalid when the end equals the start', () => {
      const { fixture } = setup();
      fillValidForm(fixture);
      fixture.componentInstance.formEndDate = '2026-05-05';
      fixture.componentInstance.formEndTime = '10:00';
      expect(fixture.componentInstance.isEndBeforeStart).toBe(true);
      expect(fixture.componentInstance.isFormValid).toBe(false);
    });

    it('is invalid when the end is before the start', () => {
      const { fixture } = setup();
      fillValidForm(fixture);
      fixture.componentInstance.formEndDate = '2026-05-04';
      fixture.componentInstance.formEndTime = '10:00';
      expect(fixture.componentInstance.isFormValid).toBe(false);
    });

    it('is invalid without a title or a start date, and fine without any end', () => {
      const { fixture } = setup();
      fillValidForm(fixture);
      fixture.componentInstance.formTitle = '   ';
      expect(fixture.componentInstance.isFormValid).toBe(false);

      fixture.componentInstance.formTitle = 'AGM';
      fixture.componentInstance.formStartDate = '';
      expect(fixture.componentInstance.isFormValid).toBe(false);

      fixture.componentInstance.formStartDate = '2026-05-05';
      expect(fixture.componentInstance.isFormValid).toBe(true);
    });
  });

  it('creates an event with the form values mapped to the API payload', () => {
    const { fixture, createEvent } = setup();
    fixture.componentInstance.openCreate();
    expect(fixture.componentInstance.formOpen).toBe(true);

    fixture.componentInstance.formTitle = '  AGM  ';
    fixture.componentInstance.formDescription = '  Yearly meeting.  ';
    fixture.componentInstance.formLocation = '  Office  ';
    fixture.componentInstance.formCategoryId = '7';
    fixture.componentInstance.formStartDate = '2026-05-05';
    fixture.componentInstance.formStartTime = '10:00';
    fixture.componentInstance.formEndDate = '2026-05-05';
    fixture.componentInstance.formEndTime = '12:00';
    fixture.componentInstance.formPublished = true;
    fixture.componentInstance.formMembersOnly = true;
    fixture.componentInstance.save();

    expect(createEvent).toHaveBeenCalledTimes(1);
    const payload = createEvent.mock.calls[0][0];
    expect(payload.title).toBe('AGM');
    expect(payload.description).toBe('Yearly meeting.');
    expect(payload.location).toBe('Office');
    expect(payload.categoryId).toBe('7');
    expect(payload.isPublished).toBe(true);
    expect(payload.isMembersOnly).toBe(true);
    expect(new Date(payload.startAt).getTime()).toBe(new Date('2026-05-05T10:00').getTime());
    expect(new Date(payload.endAt as string).getTime()).toBe(
      new Date('2026-05-05T12:00').getTime(),
    );
    expect(fixture.componentInstance.formOpen).toBe(false);
  });

  it('updates the edited event when editingId is set', () => {
    const { fixture, updateEvent, createEvent } = setup();
    fixture.componentInstance.edit(makeEvent());
    expect(fixture.componentInstance.formOpen).toBe(true);
    expect(fixture.componentInstance.editingId).toBe('3');

    fixture.componentInstance.save();
    expect(updateEvent).toHaveBeenCalledTimes(1);
    expect(updateEvent.mock.calls[0][0]).toBe('3');
    expect(updateEvent.mock.calls[0][1].title).toBe('Annual General Meeting');
    expect(createEvent).not.toHaveBeenCalled();
    expect(fixture.componentInstance.formOpen).toBe(false);
  });

  it('does not save an invalid form and surfaces no request', () => {
    const { fixture, createEvent } = setup();
    fixture.componentInstance.openCreate();
    fixture.componentInstance.save();
    expect(createEvent).not.toHaveBeenCalled();
    expect(fixture.componentInstance.formOpen).toBe(true);
  });

  it('shows the backend detail message when saving fails', () => {
    const { fixture, createEvent } = setup();
    createEvent.mockReturnValue(
      throwError(() => ({ error: { detail: 'Start must be in the future.' } })),
    );
    fixture.componentInstance.openCreate();
    fixture.componentInstance.formTitle = 'AGM';
    fixture.componentInstance.formStartDate = '2026-05-05';
    fixture.componentInstance.save();

    expect(fixture.componentInstance.saving).toBe(false);
    expect(fixture.componentInstance.saveError).toBe('Start must be in the future.');
    expect(fixture.componentInstance.formOpen).toBe(true);
  });

  it('falls back to the translated key when the save error has no detail', () => {
    const { fixture, createEvent } = setup();
    createEvent.mockReturnValue(throwError(() => new Error('network down')));
    fixture.componentInstance.openCreate();
    fixture.componentInstance.formTitle = 'AGM';
    fixture.componentInstance.formStartDate = '2026-05-05';
    fixture.componentInstance.save();

    expect(fixture.componentInstance.saveError).toBe('admin.events.errors.saveFailed');
    expect(fixture.componentInstance.saving).toBe(false);
  });

  it('reloads silently after a successful toggle of publication', () => {
    const { fixture, updateEvent, listEvents } = setup();
    listEvents.mockClear();
    const event = makeEvent({ isPublished: false });

    fixture.componentInstance.togglePublished(event);

    expect(fixture.componentInstance.togglingId).toBe(null);
    expect(updateEvent).toHaveBeenCalledTimes(1);
    expect(updateEvent.mock.calls[0][0]).toBe('3');
    expect(updateEvent.mock.calls[0][1].isPublished).toBe(true);
    expect(listEvents).toHaveBeenCalled();
  });

  it('shows an error and clears the toggling state when toggling fails', () => {
    const { fixture, updateEvent } = setup();
    updateEvent.mockReturnValue(throwError(() => new Error('boom')));
    fixture.componentInstance.events = [makeEvent()];

    fixture.componentInstance.togglePublished(makeEvent());

    expect(fixture.componentInstance.error).toBe('admin.events.errors.saveFailed');
    expect(fixture.componentInstance.togglingId).toBe(null);
  });

  it('removes the deleted row from the list on confirm', () => {
    const { fixture, deleteEvent } = setup();
    const other = makeEvent({ id: '4' });
    fixture.componentInstance.events = [makeEvent(), other];
    fixture.componentInstance.askDelete(makeEvent());
    expect(fixture.componentInstance.deleteTarget?.id).toBe('3');

    fixture.componentInstance.confirmDelete();

    expect(deleteEvent).toHaveBeenCalledWith('3');
    expect(fixture.componentInstance.events).toEqual([other]);
    expect(fixture.componentInstance.deleteTarget).toBe(null);
    expect(fixture.componentInstance.deleting).toBe(false);
  });

  it('shows an error and clears the modal when deleting fails', () => {
    const { fixture, deleteEvent } = setup();
    deleteEvent.mockReturnValue(throwError(() => new Error('boom')));
    const row = makeEvent();
    fixture.componentInstance.events = [row];

    fixture.componentInstance.askDelete(row);
    fixture.componentInstance.confirmDelete();

    expect(fixture.componentInstance.error).toBe('admin.events.errors.deleteFailed');
    expect(fixture.componentInstance.deleteTarget).toBe(null);
    expect(fixture.componentInstance.deleting).toBe(false);
    expect(fixture.componentInstance.events).toEqual([row]);
  });

  it('does nothing without manage_notices', () => {
    const { fixture, createEvent, updateEvent, deleteEvent } = setup({ canManage: false });

    fixture.componentInstance.openCreate();
    expect(fixture.componentInstance.formOpen).toBe(false);

    fixture.componentInstance.edit(makeEvent());
    expect(fixture.componentInstance.formOpen).toBe(false);

    fixture.componentInstance.formTitle = 'AGM';
    fixture.componentInstance.formStartDate = '2026-05-05';
    fixture.componentInstance.save();
    expect(createEvent).not.toHaveBeenCalled();

    fixture.componentInstance.togglePublished(makeEvent());
    expect(updateEvent).not.toHaveBeenCalled();

    fixture.componentInstance.askDelete(makeEvent());
    expect(fixture.componentInstance.deleteTarget).toBe(null);
    expect(deleteEvent).not.toHaveBeenCalled();
  });
});
