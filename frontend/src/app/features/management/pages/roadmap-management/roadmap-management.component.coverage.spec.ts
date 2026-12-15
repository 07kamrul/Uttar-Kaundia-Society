import { ChangeDetectorRef } from '@angular/core';
import { HttpErrorResponse } from '@angular/common/http';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, Subject, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import {
  RoadmapService,
  type Roadmap,
  type RoadmapArchivedCycle,
  type RoadmapItem,
  type RoadmapTimeframe,
} from '../../../../core/services/roadmap.service';
import { RoadmapManagementComponent, validateRoadmapForm } from './roadmap-management.component';

function item(overrides: Partial<RoadmapItem> = {}): RoadmapItem {
  return {
    id: 1,
    timeframeId: 10,
    text: 'Pave road',
    status: 'planned',
    targetDate: null,
    owner: null,
    note: null,
    sortOrder: 1,
    completedAt: null,
    updatedAt: null,
    ...overrides,
  };
}

const progress = { total: 3, done: 1, inProgress: 1, planned: 1, percent: 33 };

function timeframe(id: number, items: RoadmapItem[]): RoadmapTimeframe {
  return {
    ...progress,
    id,
    key: `tf${id}`,
    nameBn: `সময় ${id}`,
    nameEn: `Time ${id}`,
    windowBn: 'জানু',
    windowEn: 'Jan',
    sortOrder: id,
    items,
  };
}

const ROADMAP: Roadmap = {
  lastUpdated: '2026-01-01T00:00:00Z',
  totals: progress,
  timeframes: [
    timeframe(10, [
      item({ note: 'n', status: 'done', completedAt: '2026-01-02T00:00:00Z', owner: 'Bob' }),
      item({ id: 2, status: 'in_progress', targetDate: '2026-03-01' }),
      item({ id: 3, owner: 'Ann' }),
    ]),
    timeframe(11, []),
  ],
};

const CYCLES: RoadmapArchivedCycle[] = [
  { archivedAt: '2025-12-01T00:00:00Z', total: 1, done: 1, items: [item({ status: 'done' })] },
];

function makeService(overrides: Partial<Record<string, unknown>> = {}) {
  return {
    getRoadmap: vi.fn(() => of(ROADMAP)),
    setStatus: vi.fn(() => of(ROADMAP)),
    reorder: vi.fn(() => of(ROADMAP)),
    createItem: vi.fn(() => of(ROADMAP)),
    updateItem: vi.fn(() => of(ROADMAP)),
    deleteItem: vi.fn(() => of(ROADMAP)),
    archive: vi.fn(() => of({ archived: 2 })),
    getArchive: vi.fn(() => of(CYCLES)),
    ...overrides,
  };
}

function setup(service = makeService()) {
  TestBed.configureTestingModule({
    imports: [RoadmapManagementComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: RoadmapService, useValue: service },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(RoadmapManagementComponent);
  fixture.detectChanges();
  return { fixture, service };
}

function refresh(fixture: ComponentFixture<RoadmapManagementComponent>): void {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

const el = (f: ComponentFixture<RoadmapManagementComponent>) => f.nativeElement as HTMLElement;
const httpError = () =>
  throwError(() => new HttpErrorResponse({ status: 400, error: { detail: 'Server says no' } }));

describe('RoadmapManagementComponent template coverage', () => {
  it('renders the loading skeleton while the roadmap request is pending', () => {
    const { fixture } = setup(makeService({ getRoadmap: vi.fn(() => new Subject()) }));
    expect(el(fixture).querySelector('app-section-loader')).not.toBeNull();
  });

  it('renders the load error and retries from the retry button', () => {
    const service = makeService({ getRoadmap: vi.fn(() => throwError(() => new Error('x'))) });
    const { fixture } = setup(service);
    (el(fixture).querySelector('.error-box button') as HTMLButtonElement).click();
    expect(service.getRoadmap).toHaveBeenCalledTimes(2);
  });

  it('renders timeframes, items with meta and the empty timeframe placeholder', () => {
    const { fixture } = setup();
    expect(el(fixture).querySelectorAll('.rm-section').length).toBe(2);
    expect(el(fixture).querySelectorAll('.rm-item').length).toBe(3);
    expect(el(fixture).querySelectorAll('.rm-note').length).toBe(1);
    expect(el(fixture).querySelectorAll('.rm-meta').length).toBe(3);
    expect(el(fixture).querySelector('.rm-empty')).not.toBeNull();
  });

  it('toggles notify-on-done, moves items and sets status through the template', () => {
    const { fixture, service } = setup();
    const checkbox = el(fixture).querySelector('.rm-toolbar input') as HTMLInputElement;
    checkbox.checked = false;
    checkbox.dispatchEvent(new Event('change'));
    expect(fixture.componentInstance.notifyOnDone()).toBe(false);

    (el(fixture).querySelectorAll('.rm-order button')[1] as HTMLButtonElement).click();
    expect(service.reorder).toHaveBeenCalledWith(10, [2, 1, 3]);
    (el(fixture).querySelectorAll('.rm-order button')[3] as HTMLButtonElement).click();
    expect(service.reorder).toHaveBeenCalledTimes(2);

    (el(fixture).querySelector('.rm-item .seg-planned') as HTMLButtonElement).click();
    expect(service.setStatus).toHaveBeenCalledWith(1, 'planned', false);
  });

  it('shows action error and the archive success note', () => {
    const { fixture } = setup(makeService({ setStatus: vi.fn(httpError) }));
    fixture.componentInstance.setStatus(ROADMAP.timeframes[0].items[2], 'done');
    fixture.componentInstance.archiveDone.set(4);
    fixture.detectChanges();
    expect(el(fixture).querySelector('.error-box[role="alert"]')?.textContent).toContain(
      'Server says no',
    );
    expect(el(fixture).querySelector('.success-note')).not.toBeNull();
  });

  it('opens the create modal from the header, picks status, validates and saves', () => {
    const { fixture, service } = setup();
    const headerButtons = el(fixture).querySelectorAll<HTMLButtonElement>('.header-actions button');
    headerButtons[1].click();
    fixture.detectChanges();
    expect(el(fixture).querySelector('.modal-card')).not.toBeNull();
    (el(fixture).querySelector('.rm-status-form .seg-done') as HTMLButtonElement).click();
    fixture.debugElement
      .query((d) => d.name === 'app-date-picker')
      .triggerEventHandler('valueChange', '2026-06-01');

    const save = el(fixture).querySelector('.modal-actions .btn-primary') as HTMLButtonElement;
    save.click();
    refresh(fixture);
    expect(el(fixture).querySelector('.modal-card .error-box')).not.toBeNull();

    fixture.componentInstance.form.text = 'New item';
    save.click();
    expect(service.createItem).toHaveBeenCalledWith(
      expect.objectContaining({ status: 'done', targetDate: '2026-06-01', text: 'New item' }),
    );
  });

  it('shows the busy spinner and the save error from the server', () => {
    const pending = new Subject<Roadmap>();
    const { fixture } = setup(makeService({ createItem: vi.fn(() => pending) }));
    (el(fixture).querySelector('.rm-section-head button') as HTMLButtonElement).click();
    fixture.componentInstance.form.text = 'X';
    fixture.componentInstance.saveForm();
    refresh(fixture);
    expect(el(fixture).querySelector('.modal-actions .spinner')).not.toBeNull();
    fixture.componentInstance.closeForm();
    pending.error(new HttpErrorResponse({ status: 400, error: { detail: 'dup' } }));
    refresh(fixture);
    expect(el(fixture).querySelector('.modal-card .error-box')?.textContent).toContain('dup');
  });

  it('opens edit, shows the move hint and closes via cancel and backdrop', () => {
    const { fixture, service } = setup();
    (el(fixture).querySelector('.rm-actions .icon-btn') as HTMLButtonElement).click();
    fixture.componentInstance.form.timeframeId = 11;
    refresh(fixture);
    expect(el(fixture).querySelector('.modal-card .field-hint')).not.toBeNull();
    (el(fixture).querySelector('.modal-card') as HTMLElement).click();
    (el(fixture).querySelector('.modal-actions .btn-primary') as HTMLButtonElement).click();
    expect(service.updateItem).toHaveBeenCalled();

    fixture.componentInstance.openEdit(ROADMAP.timeframes[0].items[0]);
    fixture.detectChanges();
    (el(fixture).querySelector('.modal-actions .btn-secondary') as HTMLButtonElement).click();
    fixture.detectChanges();
    fixture.componentInstance.openCreate();
    fixture.detectChanges();
    (el(fixture).querySelector('.modal-backdrop') as HTMLElement).click();
    fixture.detectChanges();
    expect(el(fixture).querySelector('.modal-card')).toBeNull();
  });

  it('asks for delete from the row and confirms or cancels via the modal', () => {
    const { fixture, service } = setup();
    (el(fixture).querySelector('.rm-actions .icon-btn-danger') as HTMLButtonElement).click();
    fixture.detectChanges();
    const modal = fixture.debugElement.query((d) => d.name === 'app-confirm-modal');
    modal.triggerEventHandler('cancel', undefined);
    expect(fixture.componentInstance.deleteTarget()).toBeNull();
    fixture.componentInstance.deleteTarget.set(ROADMAP.timeframes[0].items[0]);
    modal.triggerEventHandler('confirm', undefined);
    expect(service.deleteItem).toHaveBeenCalledWith(1);
  });

  it('opens the archive modal, switches scope, shows busy and error, and confirms', () => {
    const pending = new Subject<{ archived: number }>();
    const { fixture, service } = setup(makeService({ archive: vi.fn(() => pending) }));
    (el(fixture).querySelectorAll('.header-actions button')[0] as HTMLButtonElement).click();
    fixture.detectChanges();
    const radios = el(fixture).querySelectorAll<HTMLInputElement>('.rm-radio input');
    radios[1].click();
    (el(fixture).querySelector('.modal-actions .btn-primary') as HTMLButtonElement).click();
    fixture.detectChanges();
    expect(el(fixture).querySelector('.modal-actions .spinner')).not.toBeNull();
    pending.error(new Error('x'));
    fixture.detectChanges();
    expect(el(fixture).querySelector('.modal-card .error-box')).not.toBeNull();
    expect(service.archive).toHaveBeenCalled();

    (el(fixture).querySelector('.modal-card') as HTMLElement).click();
    (el(fixture).querySelector('.modal-actions .btn-secondary') as HTMLButtonElement).click();
    fixture.detectChanges();
    fixture.componentInstance.openArchive();
    fixture.detectChanges();
    (el(fixture).querySelector('.modal-backdrop') as HTMLElement).click();
    fixture.detectChanges();
    expect(el(fixture).querySelector('.modal-card')).toBeNull();
  });

  it('toggles archive history showing loader, cycles and the empty message', () => {
    const pending = new Subject<RoadmapArchivedCycle[]>();
    const { fixture } = setup(makeService({ getArchive: vi.fn(() => pending) }));
    const toggle = el(fixture).querySelector('.rm-history-toggle') as HTMLButtonElement;
    toggle.click();
    fixture.detectChanges();
    expect(el(fixture).querySelector('.rm-history app-section-loader')).not.toBeNull();
    pending.next(CYCLES);
    fixture.detectChanges();
    expect(el(fixture).querySelectorAll('.rm-cycle li').length).toBe(1);
    fixture.componentInstance.history.set([]);
    fixture.detectChanges();
    expect(el(fixture).querySelector('.rm-muted')).not.toBeNull();
  });

  it('validateRoadmapForm reports each validation problem', () => {
    const base = { timeframeId: 1, text: 'ok', status: 'planned' as const, targetDate: '', owner: '', note: '', notify: true };
    expect(validateRoadmapForm({ ...base, timeframeId: null })).toBe('admin.roadmap.errors.timeframe');
    expect(validateRoadmapForm({ ...base, text: 'x'.repeat(501) })).toBe('admin.roadmap.errors.textTooLong');
    expect(validateRoadmapForm({ ...base, owner: 'x'.repeat(121) })).toBe('admin.roadmap.errors.ownerTooLong');
    expect(validateRoadmapForm({ ...base, note: 'x'.repeat(1001) })).toBe('admin.roadmap.errors.noteTooLong');
    expect(validateRoadmapForm(base)).toBe('');
  });
});
