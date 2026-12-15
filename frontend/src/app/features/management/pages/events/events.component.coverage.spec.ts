import { ChangeDetectorRef } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import type { ConfigListItem } from '../../../../core/models/admin.model';
import type { EventItem } from '../../../../core/models/content.model';
import { EventsComponent } from './events.component';

const category: ConfigListItem = {
  id: '7',
  category: 'event_category',
  value: 'agm',
  label: 'AGM',
  sortOrder: 1,
  isActive: true,
};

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
    isMembersOnly: true,
    createdAt: '2026-04-01T06:00:00+00:00',
    updatedAt: '2026-04-01T06:00:00+00:00',
    ...overrides,
  };
}

const ROWS = [
  makeEvent(),
  makeEvent({ id: '4', isPublished: false, isMembersOnly: false, endAt: null, location: null, categoryId: null }),
];

interface SetupOptions {
  rows?: EventItem[];
  listFails?: boolean;
  categoriesFail?: boolean;
}

function setup(options: SetupOptions = {}) {
  const listEvents = vi.fn(() =>
    options.listFails ? throwError(() => new Error('x')) : of(options.rows ?? ROWS),
  );
  const listConfigListItems = vi.fn(() =>
    options.categoriesFail ? throwError(() => new Error('x')) : of([category]),
  );
  const createEvent = vi.fn(() => of(makeEvent()));
  const updateEvent = vi.fn(() => of(makeEvent()));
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
      { provide: AuthService, useValue: { hasPermission: () => true } },
    ],
  });
  TestBed.inject(TranslateService).setTranslation('bn', bn);
  TestBed.inject(TranslateService).use('bn');
  const fixture = TestBed.createComponent(EventsComponent);
  fixture.detectChanges();
  return { fixture, listEvents, createEvent, updateEvent, deleteEvent };
}

function refresh(fixture: ComponentFixture<EventsComponent>): void {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

function el(fixture: ComponentFixture<EventsComponent>): HTMLElement {
  return fixture.nativeElement as HTMLElement;
}

function clickByText(fixture: ComponentFixture<EventsComponent>, text: string): void {
  const btn = Array.from(el(fixture).querySelectorAll('button')).find((b) =>
    (b.textContent ?? '').includes(text),
  );
  btn?.click();
}

describe('EventsComponent template coverage', () => {
  it('renders table rows and stacked cards for published and draft events', () => {
    // Arrange / Act
    const { fixture } = setup();

    // Assert
    expect(el(fixture).querySelectorAll('tbody tr').length).toBe(2);
    expect(el(fixture).querySelectorAll('.stacked-card').length).toBe(2);
    expect(el(fixture).textContent).toContain('AGM');
  });

  it('renders the loading skeleton while loading', () => {
    const { fixture } = setup();
    fixture.componentInstance.loading = true;
    refresh(fixture);
    expect(el(fixture).querySelector('app-section-loader')).not.toBeNull();
  });

  it('renders the error empty state with retry when loading fails', () => {
    const { fixture, listEvents } = setup({ listFails: true });
    expect(el(fixture).querySelector('[role="alert"]')).not.toBeNull();
    const retry = el(fixture).querySelector('.empty-state button') as HTMLButtonElement;
    retry.click();
    expect(listEvents).toHaveBeenCalledTimes(2);
  });

  it('renders empty states and the create-first buttons open the form', () => {
    const { fixture } = setup({ rows: [], categoriesFail: true });
    const buttons = el(fixture).querySelectorAll('.empty-state button');
    expect(buttons.length).toBe(2);
    (buttons[0] as HTMLButtonElement).click();
    (buttons[1] as HTMLButtonElement).click();
    refresh(fixture);
    expect(el(fixture).querySelector('.form-card')).not.toBeNull();
  });

  it('filters via chips and category select', () => {
    const { fixture, listEvents } = setup();
    const chips = el(fixture).querySelectorAll<HTMLButtonElement>('.filter-chip');
    chips[1].click();
    const select = el(fixture).querySelector('.filter-select') as HTMLSelectElement;
    select.value = '7';
    select.dispatchEvent(new Event('change'));
    expect(listEvents).toHaveBeenCalledTimes(3);
  });

  it('opens create form, shows validation and saves through the template', () => {
    const { fixture, createEvent } = setup();
    (el(fixture).querySelector('app-page-header button') as HTMLButtonElement).click();
    refresh(fixture);
    expect(el(fixture).querySelector('.field-hint')).not.toBeNull();

    const c = fixture.componentInstance;
    c.formTitle = 'X';
    c.formStartDate = '2026-05-05';
    c.formStartTime = '10:00';
    c.formEndDate = '2026-05-04';
    refresh(fixture);
    expect(el(fixture).querySelector('.field-error')).not.toBeNull();

    c.formEndDate = '2026-05-06';
    refresh(fixture);
    (el(fixture).querySelector('.form-actions .btn-primary') as HTMLButtonElement).click();
    expect(createEvent).toHaveBeenCalled();
  });

  it('shows the save error and saving label, then cancels', () => {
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
    fixture.componentInstance.formStartDate = '2026-01-01';
    fixture.componentInstance.formEndDate = '2026-01-02';
    refresh(fixture);
    const dates = fixture.debugElement.queryAll((d) => d.name === 'app-date-picker');
    const times = fixture.debugElement.queryAll((d) => d.name === 'app-time-picker');
    dates[0].triggerEventHandler('valueChange', '2026-02-01');
    dates[1].triggerEventHandler('valueChange', '2026-02-02');
    times[0].triggerEventHandler('valueChange', '09:00');
    times[1].triggerEventHandler('valueChange', '11:00');
    const c = fixture.componentInstance;
    expect([c.formStartDate, c.formEndDate, c.formStartTime, c.formEndTime]).toEqual([
      '2026-02-01',
      '2026-02-02',
      '09:00',
      '11:00',
    ]);
  });

  it('row action buttons edit, toggle and delete in both table and cards', () => {
    const { fixture, updateEvent, deleteEvent } = setup();
    const rowButtons = el(fixture).querySelectorAll<HTMLButtonElement>(
      '.row-actions button, .stacked-card-actions button',
    );
    rowButtons.forEach((b) => b.click());
    expect(updateEvent).toHaveBeenCalled();
    expect(fixture.componentInstance.deleteTarget).not.toBeNull();
    refresh(fixture);

    const modal = fixture.debugElement.query((d) => d.name === 'app-confirm-modal');
    modal.triggerEventHandler('cancel', undefined);
    expect(fixture.componentInstance.deleteTarget).toBeNull();
    fixture.componentInstance.askDelete(ROWS[0]);
    refresh(fixture);
    modal.triggerEventHandler('confirm', undefined);
    expect(deleteEvent).toHaveBeenCalledWith('3');
  });
});
