import { signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import { ActivatedRoute, Router, convertToParamMap, provideRouter } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, beforeEach, vi } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import { GovernanceService } from '../../../../core/services/governance.service';
import { LanguageService } from '../../../../core/services/language.service';
import { ResolutionBookService, type MeetingDetail } from '../../../../core/services/resolution-book.service';
import { MeetingFormComponent } from './meeting-form.component';

const DRAFT_KEY = 'ukams_resolution_book_draft';

function detail(overrides: Partial<MeetingDetail> = {}): MeetingDetail {
  return {
    id: 4,
    meetingNo: 'M-004',
    date: '2026-01-10',
    time: null,
    meetingType: 'offline',
    chairperson: 'Chair',
    nextMeetingDate: null,
    status: 'scheduled',
    councilType: 'standing',
    noticePublishedAt: null,
    scheduledStartAt: '2026-10-08T20:30',
    quorumPresent: null,
    quorumRequired: null,
    quorumAcknowledged: false,
    resolutionCount: 0,
    attendancePresent: 0,
    attendanceTotal: 0,
    attendancePercent: 0,
    agenda: 'Agenda',
    summary: null,
    createdBy: null,
    castingVoteUsed: false,
    updatedAt: null,
    resolutions: [],
    attendance: [],
    recordings: [],
    ...overrides,
  };
}

interface Options {
  id?: string;
  get?: () => Observable<MeetingDetail>;
  members?: () => Observable<unknown[]>;
  constants?: () => Observable<unknown>;
}

function setup(opts: Options = {}) {
  const service = {
    getMeeting: vi.fn(opts.get ?? (() => of(detail()))),
    suggestMeetingNo: vi.fn((_date: string) => of({ meetingNo: 'AUTO-1', available: true })),
    createMeeting: vi.fn((_input: object) => of(detail({ id: 9 }))),
    updateMeeting: vi.fn((_id: number, _changes: Record<string, unknown>) => of(detail())),
    uploadRecording: vi.fn((_id: number, _file: File): Observable<unknown> => of({})),
  };
  const members = [
    { id: '1', memberId: 'M1', status: 'approved', fullName: 'Alice', mobile: '', dueInstallments: 0 },
    { id: '2', memberId: 'M2', status: 'approved', fullName: 'Bob', mobile: '', dueInstallments: 0 },
    { id: '3', memberId: 'M3', status: 'pending', fullName: 'Pending', mobile: '', dueInstallments: 0 },
  ];
  TestBed.configureTestingModule({
    imports: [MeetingFormComponent],
    providers: [
      provideTranslateService(),
      provideRouter([]),
      { provide: LanguageService, useValue: { lang: signal('en') } },
      { provide: AdminService, useValue: { listMembers: opts.members ?? (() => of(members)) } },
      {
        provide: GovernanceService,
        useValue: { constants: opts.constants ?? (() => of({ quorum: {}, council_size: 11 })) },
      },
      { provide: ResolutionBookService, useValue: service },
      {
        provide: ActivatedRoute,
        useValue: { snapshot: { paramMap: convertToParamMap(opts.id ? { id: opts.id } : {}) } },
      },
    ],
  });
  const navigate = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
  const fixture = TestBed.createComponent(MeetingFormComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  const render = () => fixture.detectChanges();
  const child = (selector: string, index = 0) => fixture.debugElement.queryAll(By.css(selector))[index];
  return { fixture, component: fixture.componentInstance, el, service, navigate, render, child };
}

function fillValid(component: MeetingFormComponent): void {
  component.date.set('2026-01-10');
  component.chairperson.set('Chair');
  component.agenda.set('Agenda');
  component.updateResolution(0, { decision: 'Decide' });
}

function typeInto(el: Element | null, value: string, event = 'input'): void {
  (el as HTMLInputElement).value = value;
  el!.dispatchEvent(new Event(event));
}

function installMemoryStorage(): void {
  const store = new Map<string, string>();
  const storage = {
    getItem: (k: string) => store.get(k) ?? null,
    setItem: (k: string, v: string) => void store.set(k, String(v)),
    removeItem: (k: string) => void store.delete(k),
    clear: () => store.clear(),
    key: (i: number) => Array.from(store.keys())[i] ?? null,
    get length() {
      return store.size;
    },
  };
  Object.defineProperty(globalThis, "localStorage", { value: storage, configurable: true, writable: true });
}

beforeEach(() => installMemoryStorage());
afterEach(() => {
  localStorage.clear();
  vi.restoreAllMocks();
});

describe('MeetingFormComponent create mode', () => {
  it('suggests a meeting number, filters approved members and saves drafts', () => {
    const { component, el, render } = setup();
    expect(component.meetingNo()).toBe('AUTO-1');
    expect(component.memberOptions().length).toBe(2);
    expect(el.querySelector('.page-subtitle')).not.toBeNull();
    expect(el.querySelector('.rb-hint')?.textContent).toContain('rb.form.autoNo');
    component.agenda.set('Draft');
    render();
    expect(JSON.parse(localStorage.getItem(DRAFT_KEY)!).agenda).toBe('Draft');
  });

  it('keeps member options empty when loading members fails and skips suggestion when manual', () => {
    const { component } = setup({ members: () => throwError(() => new Error('x')) });
    expect(component.memberOptions()).toEqual([]);
  });

  it('wires every template input to the form state', () => {
    const { component, el, render, child, service } = setup();
    typeInto(el.querySelector('#meeting-no'), 'MANUAL');
    expect(component.meetingNoAuto()).toBe(false);
    expect(component.meetingNo()).toBe('MANUAL');
    child('app-date-picker', 0).triggerEventHandler('valueChange', '2026-02-02');
    expect(component.date()).toBe('2026-02-02');
    child('app-time-picker', 0).triggerEventHandler('valueChange', '09:30');
    expect(component.time()).toBe('09:30');
    (el.querySelectorAll('.rb-toggle-btn')[1] as HTMLButtonElement).click();
    expect(component.meetingType()).toBe('offline');
    (el.querySelectorAll('.rb-toggle-btn')[0] as HTMLButtonElement).click();
    expect(component.meetingType()).toBe('online');
    child('app-member-picker', 0).triggerEventHandler('selectionChange', [1]);
    expect(component.chairperson()).toBe('Alice');
    child('app-date-picker', 1).triggerEventHandler('valueChange', '2026-03-03');
    expect(component.nextMeetingDate()).toBe('2026-03-03');
    const selects = el.querySelectorAll('select.rb-select');
    typeInto(selects[0], 'scheduled', 'change');
    expect(component.status()).toBe('scheduled');
    typeInto(selects[1], 'agm', 'change');
    expect(component.councilType()).toBe('agm');
    child('app-date-picker', 2).triggerEventHandler('valueChange', '2026-04-04');
    child('app-time-picker', 1).triggerEventHandler('valueChange', '18:00');
    expect(component.scheduledStartTime()).toBe('18:00');
    typeInto(el.querySelector('#agenda'), 'Agenda');
    typeInto(el.querySelector('#summary'), 'Summary');
    expect(component.summary()).toBe('Summary');
    child('app-member-picker', 1).triggerEventHandler('selectionChange', [1, 2]);
    render();
    expect(el.querySelectorAll('.rb-attendance-edit-row').length).toBe(2);
    const toggles = el.querySelectorAll('.rb-attendance-edit-row .rb-toggle-btn');
    (toggles[0] as HTMLButtonElement).click();
    (toggles[1] as HTMLButtonElement).click();
    (toggles[0] as HTMLButtonElement).click();
    expect(component.attendanceStatus()[1]).toBe('present');
    (el.querySelector('.rb-section-head-actions button') as HTMLButtonElement).click();
    expect(component.presentCount()).toBe(2);
    render();

    typeInto(el.querySelector('#decision-0'), 'Decision');
    typeInto(el.querySelector('#vote-for-0'), '1');
    typeInto(el.querySelector('#vote-against-0'), '1');
    typeInto(el.querySelector('#vote-neutral-0'), 'x');
    render();
    typeInto(el.querySelectorAll('.rb-resolution-editor select')[0], 'open', 'change');
    expect(component.resolutions()[0].voteMode).toBe('open');
    typeInto(el.querySelectorAll('.rb-resolution-editor select')[1], 'for', 'change');
    typeInto(el.querySelector('.rb-resolution-editor input[maxlength="1000"]'), 'note');
    child('app-member-picker', 2).triggerEventHandler('selectionChange', [2]);
    child('app-date-picker', 3).triggerEventHandler('valueChange', '2026-05-05');
    typeInto(el.querySelector('#task-0'), 'Task');
    expect(component.resolutions()[0]).toMatchObject({
      decision: 'Decision',
      voteFor: 1,
      voteAgainst: 1,
      voteNeutral: 0,
      castingVote: 'for',
      castingNote: 'note',
      assignedTo: [2],
      dueDate: '2026-05-05',
      task: 'Task',
    });
    const notify = el.querySelector('.rb-form-actions input[type="checkbox"]') as HTMLInputElement;
    notify.checked = false;
    notify.dispatchEvent(new Event('change'));
    expect(component.notify()).toBe(false);
    expect(service.suggestMeetingNo).toHaveBeenCalledTimes(1);
  });

  it('suggests a new number on date change while auto', () => {
    const { component, service } = setup();
    component.onDateChange('2026-05-05');
    expect(service.suggestMeetingNo).toHaveBeenLastCalledWith('2026-05-05');
    component.editMeetingNo();
    component.onDateChange('2026-06-06');
    expect(service.suggestMeetingNo).toHaveBeenCalledTimes(2);
  });

  it('keeps the chairperson name when the id is unknown', () => {
    const { component } = setup();
    component.chairperson.set('Typed');
    component.onChairpersonChange([999]);
    expect(component.chairperson()).toBe('Typed');
    expect(component.memberName(999)).toBe('#999');
  });

  it('adds and removes resolutions, resetting the last one', () => {
    const { component, el, render } = setup();
    (Array.from(el.querySelectorAll('button')).find((b) =>
      b.textContent?.includes('rb.form.addResolution'),
    ) as HTMLButtonElement).click();
    render();
    expect(component.resolutions().length).toBe(2);
    (el.querySelector('.rb-resolution-editor-head button') as HTMLButtonElement).click();
    expect(component.resolutions().length).toBe(1);
    component.updateResolution(0, { decision: 'x' });
    component.removeResolution(0);
    expect(component.resolutions()[0].decision).toBe('');
  });

  it('shows the votes-exceed warning', () => {
    const { component, el, render } = setup();
    component.updateResolution(0, { voteFor: 3 });
    render();
    expect(el.textContent).toContain('rb.form.votesExceedInline');
  });

  it('shows notice hints for AGM and emergency sittings', () => {
    const { component, el, render } = setup();
    component.councilType.set('emergency');
    render();
    expect(el.textContent).toContain('rb.form.noticeEmergency');
    component.councilType.set('agm');
    render();
    expect(el.textContent).toContain('rb.form.noticeAgm');
    expect(component.quorumRequiredDisplay()).toBeNull();
  });

  it('has no notice hint or quorum without constants', () => {
    const { component } = setup({ constants: () => throwError(() => new Error('x')) });
    expect(component.noticeInfoText()).toBe('');
    expect(component.quorumRequiredDisplay()).toBeNull();
  });

  it('shows the quorum shortfall box with acknowledgement', () => {
    const { component, el, render } = setup();
    render();
    expect(el.textContent).toContain('rb.form.quorumShortfall');
    const ack = el.querySelector('.rb-warn-box input[type="checkbox"]') as HTMLInputElement;
    ack.checked = true;
    ack.dispatchEvent(new Event('change'));
    expect(component.acknowledgeNoQuorum()).toBe(true);
    component.status.set('scheduled');
    expect(component.belowQuorum()).toBe(false);
  });

  it('queues, lists and removes files and rejects oversized files', () => {
    const { component, el, render } = setup();
    const input = el.querySelector('.rb-dropzone input') as HTMLInputElement;
    const files = [new File(['a'], 'a.txt'), new File([new Uint8Array(2048)], 'b.txt')];
    Object.defineProperty(input, 'files', { value: files, configurable: true });
    input.dispatchEvent(new Event('change'));
    render();
    expect(el.querySelectorAll('.rb-file-row').length).toBe(2);
    (el.querySelector('.rb-file-row button') as HTMLButtonElement).click();
    expect(component.files().length).toBe(1);
    const big = { size: 200 * 1024 * 1024, name: 'big' } as File;
    component.onFilesSelected({ target: { files: [big], value: '' } } as unknown as Event);
    render();
    expect(el.querySelector('.error-box')?.textContent).toContain('rb.form.fileTooLarge');
    component.onFilesSelected({ target: { files: null, value: '' } } as unknown as Event);
    expect(component.error()).toBe('');
  });

  it('formats sizes and counts characters', () => {
    const { component } = setup();
    expect(component.formatFileSize(10)).toBe('10 B');
    expect(component.formatFileSize(2048)).toBe('2 KB');
    expect(component.formatFileSize(3 * 1024 * 1024)).toBe('3 MB');
    expect(component.charCount('abc', 10)).toBe('3 / 10');
    expect(component.toInt('-1')).toBe(0);
    expect(component.toInt('2.7')).toBe(2);
  });
});

describe('MeetingFormComponent drafts', () => {
  it('restores a saved draft and skips the suggestion', () => {
    localStorage.setItem(
      DRAFT_KEY,
      JSON.stringify({ meetingNo: 'D-1', date: '2026-01-01', agenda: 'A', resolutions: [{ decision: 'R' }] }),
    );
    const { component, service } = setup();
    expect(component.meetingNo()).toBe('D-1');
    expect(component.meetingNoAuto()).toBe(false);
    expect(component.resolutions()[0]).toMatchObject({ decision: 'R', status: 'pending' });
    expect(service.suggestMeetingNo).not.toHaveBeenCalled();
  });

  it('restores a minimal draft with defaults', () => {
    localStorage.setItem(DRAFT_KEY, JSON.stringify({ agenda: 'Only agenda' }));
    const { component } = setup();
    expect(component.meetingNoAuto()).toBe(true);
    expect(component.resolutions().length).toBe(1);
    expect(component.status()).toBe('completed');
  });

  it('ignores empty and corrupt drafts', () => {
    localStorage.setItem(DRAFT_KEY, JSON.stringify({ time: '10:00' }));
    const first = setup();
    expect(first.component.agenda()).toBe('');
    TestBed.resetTestingModule();
    localStorage.setItem(DRAFT_KEY, '{bad json');
    const second = setup();
    expect(second.component.agenda()).toBe('');
  });
});

describe('MeetingFormComponent submit (create)', () => {
  it('does nothing when the form is invalid', () => {
    const { component, service } = setup();
    component.submit();
    expect(service.createMeeting).not.toHaveBeenCalled();
  });

  it('creates a meeting without files and navigates', () => {
    const { component, service, navigate, el } = setup();
    fillValid(component);
    component.onAttendanceChange([1, 2]);
    component.setAttendanceStatus(1, 'present');
    component.scheduledStartDate.set('2026-01-10');
    el.querySelector('form')!.dispatchEvent(new Event('submit'));
    expect(service.createMeeting).toHaveBeenCalled();
    const input = service.createMeeting.mock.calls[0][0] as Record<string, unknown>;
    expect(input['meetingNo']).toBeNull();
    expect(input['scheduledStartAt']).toBe('2026-01-10T00:00');
    expect(input['attendance']).toEqual([
      { memberId: 1, status: 'present' },
      { memberId: 2, status: 'absent' },
    ]);
    expect(navigate).toHaveBeenCalledWith(['/resolution-book/meeting', 9]);
    expect(localStorage.getItem(DRAFT_KEY)).toBeNull();
  });

  it('uploads queued files before navigating', () => {
    const { component, service, navigate } = setup();
    fillValid(component);
    component.editMeetingNo();
    component.files.set([
      { file: new File(['a'], 'a'), name: 'a', size: 1 },
      { file: new File(['b'], 'b'), name: 'b', size: 1 },
    ]);
    component.submit();
    expect(service.uploadRecording).toHaveBeenCalledTimes(2);
    expect(navigate).toHaveBeenCalledTimes(1);
  });

  it('reports a single upload error when several uploads fail', () => {
    const { component, service, navigate } = setup();
    fillValid(component);
    service.uploadRecording.mockImplementation(() => throwError(() => new Error('x')));
    component.files.set([
      { file: new File(['a'], 'a'), name: 'a', size: 1 },
      { file: new File(['b'], 'b'), name: 'b', size: 1 },
    ]);
    component.submit();
    expect(component.error()).toBe('rb.recordings.uploadError');
    expect(component.saving()).toBe(false);
    expect(navigate).not.toHaveBeenCalled();
  });

  it('retries only the failed upload without creating the meeting again', () => {
    // Regression: a retry after a failed upload used to call createMeeting again (duplicate meeting).
    const { component, service, navigate } = setup();
    fillValid(component);
    const fileA = new File(['a'], 'a');
    const fileB = new File(['b'], 'b');
    service.uploadRecording.mockImplementation((_id: number, file: File) =>
      file === fileB ? throwError(() => new Error('x')) : of({}),
    );
    component.files.set([
      { file: fileA, name: 'a', size: 1 },
      { file: fileB, name: 'b', size: 1 },
    ]);
    component.submit();
    expect(component.error()).toBe('rb.recordings.uploadError');
    expect(component.files().map((f) => f.name)).toEqual(['b']);

    service.uploadRecording.mockClear();
    service.uploadRecording.mockImplementation(() => of({}));
    component.submit();

    expect(service.createMeeting).toHaveBeenCalledTimes(1);
    expect(service.uploadRecording).toHaveBeenCalledTimes(1);
    expect(service.uploadRecording.mock.calls[0][1]).toBe(fileB);
    expect(navigate).toHaveBeenCalledTimes(1);
  });

  it.each([
    [{ status: 409, error: { detail: 'কোরাম নেই' } }, 'কোরাম নেই', true],
    [{ status: 409, error: {} }, 'rb.form.duplicateNo', false],
    [{ status: 422, error: {} }, 'rb.form.votesExceed', false],
    [{ status: 422, error: { detail: 'Bad votes' } }, 'Bad votes', false],
    [{ status: 500 }, 'rb.form.submitError', false],
    [{ status: 400, error: { detail: 'Nope' } }, 'Nope', false],
  ])('maps create error %o to %s', (err, message, quorum) => {
    const { component, service, el, render } = setup();
    fillValid(component);
    component.status.set('scheduled');
    service.createMeeting.mockImplementation(() => throwError(() => err));
    component.submit();
    render();
    expect(component.error()).toBe(message);
    expect(component.quorumRejected()).toBe(quorum);
    expect(el.querySelector('.error-box')).not.toBeNull();
  });

  it('shows the quorum-rejected message once the server rejects', () => {
    const { component, el, render } = setup({ constants: () => of(null) });
    component.quorumRejected.set(true);
    render();
    expect(el.textContent).toContain('rb.form.quorumRejected');
  });

  it('ignores submit while saving and shows the spinner', () => {
    const { component, service, el, render } = setup();
    fillValid(component);
    component.saving.set(true);
    render();
    expect(el.querySelector('.rb-form-actions .spinner')).not.toBeNull();
    component.submit();
    expect(service.createMeeting).not.toHaveBeenCalled();
  });
});

describe('MeetingFormComponent edit mode', () => {
  it('shows the loading skeleton while fetching', () => {
    const { el } = setup({ id: '4', get: () => NEVER });
    expect(el.querySelector('.skeleton-line')).not.toBeNull();
  });

  it('loads an existing meeting and splits the scheduled start', () => {
    const { component, el } = setup({ id: '4' });
    expect(component.editId()).toBe(4);
    expect(component.meetingNo()).toBe('M-004');
    expect(component.scheduledStartDate()).toBe('2026-10-08');
    expect(component.scheduledStartTime()).toBe('20:30');
    expect(el.querySelector('.page-subtitle')).toBeNull();
    expect(el.querySelector('.rb-dropzone')).toBeNull();
  });

  it('handles missing optional fields and invalid scheduled start', () => {
    const { component } = setup({
      id: '4',
      get: () =>
        of(detail({ scheduledStartAt: 'garbage', time: '11:00', summary: 'S', nextMeetingDate: '2026-02-02' })),
    });
    expect(component.scheduledStartDate()).toBe('');
    expect(component.time()).toBe('11:00');
  });

  it('shows a load error', () => {
    const { component } = setup({ id: '4', get: () => throwError(() => new Error('x')) });
    expect(component.error()).toBe('rb.loadError');
    expect(component.loading()).toBe(false);
  });

  it('updates the meeting with scheduled start and quorum acknowledgement', () => {
    const { component, service, navigate } = setup({ id: '4' });
    fillValid(component);
    component.status.set('completed');
    component.acknowledgeNoQuorum.set(true);
    component.submit();
    const changes = service.updateMeeting.mock.calls[0][1];
    expect(changes['scheduled_start_at']).toBe('2026-10-08T20:30');
    expect(changes['acknowledge_no_quorum']).toBe(true);
    expect(navigate).toHaveBeenCalledWith(['/resolution-book/meeting', 4]);
  });

  it('omits scheduled start when cleared and reports update errors', () => {
    const { component, service } = setup({ id: '4' });
    fillValid(component);
    component.status.set('scheduled');
    component.scheduledStartDate.set('');
    service.updateMeeting.mockImplementation(() => throwError(() => ({ status: 500 })));
    component.submit();
    expect('scheduled_start_at' in service.updateMeeting.mock.calls[0][1]).toBe(false);
    expect(component.error()).toBe('rb.form.submitError');
  });
});
