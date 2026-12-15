import { signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { ActivatedRoute, Router, convertToParamMap, provideRouter } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import { AuthService } from '../../../../core/services/auth.service';
import { GovernanceService } from '../../../../core/services/governance.service';
import { LanguageService } from '../../../../core/services/language.service';
import {
  ResolutionBookService,
  type MeetingDetail,
  type Recording,
  type Resolution,
} from '../../../../core/services/resolution-book.service';
import { MeetingDetailComponent } from './meeting-detail.component';

function resolution(overrides: Partial<Resolution> = {}): Resolution {
  return {
    id: 10,
    meetingId: 1,
    resolutionNo: 1,
    decision: 'Fix the road',
    voteFor: 3,
    voteAgainst: 3,
    voteNeutral: 1,
    assignedTo: { id: 5, fullName: 'Assignee', memberId: 'M5' },
    task: 'Call contractor',
    dueDate: '2026-03-01',
    status: 'pending',
    voteMode: 'open',
    castingVote: 'for',
    castingNote: 'Chair decided',
    openChoices: [
      { member: { id: 1, fullName: 'A', memberId: null }, choice: 'for' },
      { member: { id: 2, fullName: 'B', memberId: null }, choice: 'against' },
      { member: { id: 3, fullName: 'C', memberId: null }, choice: 'neutral' },
    ],
    updatedAt: null,
    ...overrides,
  };
}

function recording(overrides: Partial<Recording> = {}): Recording {
  return {
    id: 7,
    meetingId: 1,
    originalName: 'clip.mp4',
    fileType: 'video',
    fileSize: 2048,
    uploadedBy: 'Admin',
    uploadedAt: '2026-01-11',
    ...overrides,
  };
}

function detail(overrides: Partial<MeetingDetail> = {}): MeetingDetail {
  return {
    id: 1,
    meetingNo: 'M-001',
    date: '2026-01-10',
    time: '10:00',
    meetingType: 'online',
    chairperson: 'Chair',
    nextMeetingDate: '2026-02-10',
    status: 'scheduled',
    councilType: 'executive',
    noticePublishedAt: '2026-01-01T10:00:00Z',
    scheduledStartAt: '2026-01-10T10:00:00Z',
    quorumPresent: null,
    quorumRequired: null,
    quorumAcknowledged: false,
    resolutionCount: 1,
    attendancePresent: 2,
    attendanceTotal: 3,
    attendancePercent: 66,
    agenda: 'Agenda text',
    summary: null,
    createdBy: 'Admin',
    castingVoteUsed: false,
    updatedAt: '2026-01-12',
    resolutions: [resolution()],
    attendance: [
      { member: { id: 1, fullName: 'A', memberId: null }, status: 'present' },
      { member: { id: 2, fullName: 'B', memberId: null }, status: 'absent' },
    ],
    recordings: [recording(), recording({ id: 8, fileType: 'audio', uploadedBy: null, uploadedAt: null })],
    ...overrides,
  };
}

interface Options {
  id?: string | null;
  get?: () => Observable<MeetingDetail>;
  perms?: string[];
  constants?: () => Observable<unknown>;
}

function setup(opts: Options = {}) {
  const service = {
    getMeeting: vi.fn(opts.get ?? (() => of(detail()))),
    downloadPdf: vi.fn(() => of(new Blob(['%PDF']))),
    updateResolution: vi.fn((_id: number, _changes: object) => of(resolution({ status: 'done' }))),
    publishNotice: vi.fn((_id: number, _override: boolean) => of(detail())),
    completeMeeting: vi.fn((_id: number, _ack: boolean) => of(detail({ status: 'completed' }))),
    uploadRecording: vi.fn((_id: number, _file: File) => of(recording({ id: 99 }))),
    downloadRecording: vi.fn((_id: number) => of(new Blob(['x']))),
  };
  const perms = opts.perms ?? ['manage_resolution_book', 'meeting.manage', 'vote_record.manage'];
  TestBed.configureTestingModule({
    imports: [MeetingDetailComponent],
    providers: [
      provideTranslateService(),
      provideRouter([]),
      { provide: LanguageService, useValue: { lang: signal('en') } },
      { provide: AuthService, useValue: { hasPermission: (k: string) => perms.includes(k) } },
      {
        provide: GovernanceService,
        useValue: {
          constants: opts.constants ?? (() => of({ quorum: {}, council_size: 11 })),
        },
      },
      { provide: ResolutionBookService, useValue: service },
      {
        provide: ActivatedRoute,
        useValue: { snapshot: { paramMap: convertToParamMap(opts.id === null ? {} : { id: opts.id ?? '1' }) } },
      },
    ],
  });
  const router = TestBed.inject(Router);
  const navigate = vi.spyOn(router, 'navigate').mockResolvedValue(true);
  const fixture = TestBed.createComponent(MeetingDetailComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  const render = () => fixture.detectChanges();
  const clickTab = (index: number) => {
    (el.querySelectorAll('.rb-tab')[index] as HTMLButtonElement).click();
    render();
  };
  return { fixture, component: fixture.componentInstance, el, service, navigate, render, clickTab };
}

function httpError(status: number, detail?: string) {
  return () => throwError(() => ({ status, error: detail ? { detail } : {} }));
}

afterEach(() => {
  vi.useRealTimers();
  vi.restoreAllMocks();
});

describe('MeetingDetailComponent loading states', () => {
  it('redirects when the route id is invalid', () => {
    const { navigate, service } = setup({ id: null });
    expect(navigate).toHaveBeenCalledWith(['/resolution-book']);
    expect(service.getMeeting).not.toHaveBeenCalled();
  });

  it('shows skeletons while loading', () => {
    const { el } = setup({ get: () => NEVER });
    expect(el.querySelector('.rb-skeletons')).not.toBeNull();
  });

  it('shows an error with retry', () => {
    let fail = true;
    const { el, render, service } = setup({
      get: () => (fail ? throwError(() => new Error('x')) : of(detail())),
    });
    expect(el.querySelector('.error-box')).not.toBeNull();
    fail = false;
    (el.querySelector('.error-box button') as HTMLButtonElement).click();
    render();
    expect(service.getMeeting).toHaveBeenCalledTimes(2);
    expect(el.querySelector('.rb-tabs')).not.toBeNull();
  });

  it('falls back to no quorum when constants fail', () => {
    const { component } = setup({ constants: () => throwError(() => new Error('x')) });
    expect(component.quorumRequired()).toBeNull();
    expect(component.belowQuorum()).toBe(false);
  });

  it('uses the configured executive quorum', () => {
    const { component } = setup({ constants: () => of({ quorum: { executive: 4 }, council_size: 11 }) });
    expect(component.quorumRequired()).toBe(4);
    expect(component.belowQuorum()).toBe(true);
  });

  it('load() is a no-op without an id', () => {
    const { component, service } = setup({ id: null });
    component.load();
    expect(service.getMeeting).not.toHaveBeenCalled();
  });
});

describe('MeetingDetailComponent overview tab', () => {
  it('renders the overview with quorum warning, acknowledgement and notice controls', () => {
    const { el } = setup();
    expect(el.querySelector('.page-title')?.textContent).toContain('M-001');
    expect(el.querySelector('.rb-warn-box')).not.toBeNull();
    expect(el.querySelector('.rb-quorum-box input[type="checkbox"]')).not.toBeNull();
    expect(el.querySelector('.rb-notice-box')).not.toBeNull();
    expect(el.querySelector('.rb-edited')?.textContent).toContain('rb.detail.createdBy');
  });

  it('renders a recorded quorum with acknowledgement and AGM null quorum', () => {
    const { el } = setup({
      get: () =>
        of(
          detail({
            quorumPresent: 4,
            quorumRequired: 6,
            quorumAcknowledged: true,
            councilType: 'agm',
            status: 'completed',
            scheduledStartAt: null,
            noticePublishedAt: null,
            nextMeetingDate: null,
            summary: 'Summary',
            createdBy: null,
            time: null,
          }),
        ),
      perms: [],
    });
    expect(el.querySelector('.ds-tag-amber')).not.toBeNull();
    expect(el.querySelector('.rb-notice-box')).toBeNull();
    expect(el.querySelector('.rb-edited')).toBeNull();
  });

  it('treats AGM without recorded quorum as having no floor', () => {
    const { component } = setup({ get: () => of(detail({ councilType: 'agm' })) });
    expect(component.quorumRequired()).toBeNull();
  });

  it('completes the meeting with acknowledgement and handles a 409', () => {
    const { el, render, service, component } = setup();
    const ack = el.querySelector('.rb-quorum-box input[type="checkbox"]') as HTMLInputElement;
    ack.checked = true;
    ack.dispatchEvent(new Event('change'));
    (el.querySelector('.rb-quorum-box button') as HTMLButtonElement).click();
    render();
    expect(service.completeMeeting).toHaveBeenCalledWith(1, true);
    expect(component.meeting()?.status).toBe('completed');

    service.completeMeeting.mockImplementation(httpError(409, 'No quorum'));
    component.completeAcknowledge.set(true);
    component.completeMeeting();
    render();
    expect(component.completeError()).toBe('No quorum');
    expect(component.completeAcknowledge()).toBe(false);
    expect(el.querySelector('.rb-quorum-box .error-box')).not.toBeNull();

    service.completeMeeting.mockImplementation(httpError(500));
    component.completeMeeting();
    expect(component.completeError()).toBe('rb.detail.actionError');
  });

  it('ignores completeMeeting while busy and shows the spinner', () => {
    const { component, service, render, el } = setup();
    component.completeBusy.set(true);
    component.noticeBusy.set(true);
    render();
    expect(el.querySelectorAll('.rb-quorum-box .spinner, .rb-notice-box .spinner').length).toBe(2);
    component.completeMeeting();
    component.publishNotice();
    expect(service.completeMeeting).not.toHaveBeenCalled();
    expect(service.publishNotice).not.toHaveBeenCalled();
  });

  it('publishes a notice, offers an override on 409 and retries with it', () => {
    const { el, render, service, component } = setup();
    service.publishNotice.mockImplementation(httpError(409, 'Too short'));
    (el.querySelector('.rb-notice-box button') as HTMLButtonElement).click();
    render();
    expect(component.overrideOffered()).toBe(true);
    expect(el.querySelector('.rb-notice-box .error-box')?.textContent).toContain('Too short');
    const box = el.querySelector('.rb-notice-box input[type="checkbox"]') as HTMLInputElement;
    box.checked = true;
    box.dispatchEvent(new Event('change'));
    service.publishNotice.mockImplementation(() => of(detail()));
    (el.querySelector('.rb-notice-box button') as HTMLButtonElement).click();
    render();
    expect(service.publishNotice).toHaveBeenLastCalledWith(1, true);
    expect(component.overrideOffered()).toBe(false);

    service.publishNotice.mockImplementation(httpError(500));
    component.publishNotice();
    expect(component.noticeError()).toBe('rb.detail.actionError');
    expect(component.overrideOffered()).toBe(false);
  });

  it('downloads the PDF and reports export errors', () => {
    vi.useFakeTimers();
    const createUrl = vi.fn(() => 'blob:x');
    const revokeUrl = vi.fn();
    Object.assign(URL, { createObjectURL: createUrl, revokeObjectURL: revokeUrl });
    const { el, render, service, component } = setup();
    const click = vi.spyOn(HTMLAnchorElement.prototype, 'click').mockImplementation(() => undefined);
    (el.querySelector('.header-actions button') as HTMLButtonElement).click();
    vi.advanceTimersByTime(1000);
    expect(click).toHaveBeenCalled();
    expect(revokeUrl).toHaveBeenCalledWith('blob:x');

    service.downloadPdf.mockImplementation(() => throwError(() => new Error('x')));
    component.downloadPdf();
    render();
    expect(el.querySelector('.error-box')?.textContent).toContain('rb.exportError');

    component.pdfBusy.set(true);
    render();
    expect(el.querySelector('.header-actions .spinner')).not.toBeNull();
  });

  it('formats date-times, including invalid and empty values', () => {
    const { component } = setup();
    expect(component.dateTime(null)).toBe('');
    expect(component.dateTime('nope')).toBe('nope');
    expect(component.dateTime('2026-01-01T10:00:00Z')).not.toBe('');
  });
});

describe('MeetingDetailComponent other tabs', () => {
  it('renders attendance and the empty attendance state', () => {
    const { el, clickTab, component, render } = setup();
    clickTab(1);
    expect(el.querySelectorAll('.rb-attendance-row').length).toBe(2);
    component.meeting.set(detail({ attendance: [] }));
    render();
    expect(el.querySelector('.rb-empty-inline')).not.toBeNull();
  });

  it('renders manager resolution controls and updates status, mode and casting vote', () => {
    const { el, clickTab, service, component, render } = setup();
    clickTab(2);
    expect(el.querySelectorAll('.rb-open-choice-list .ds-tag').length).toBe(3);
    expect(el.querySelector('.rb-casting-note')).not.toBeNull();
    expect(el.querySelector('.rb-resolution-head + p')).not.toBeNull();
    const selects = el.querySelectorAll('.rb-resolution select');
    (selects[0] as HTMLSelectElement).value = 'done';
    selects[0].dispatchEvent(new Event('change'));
    expect(service.updateResolution).toHaveBeenCalledWith(10, { status: 'done' });
    render();
    (el.querySelectorAll('.rb-resolution select')[1] as HTMLSelectElement).value = '';
    el.querySelectorAll('.rb-resolution select')[1].dispatchEvent(new Event('change'));
    expect(service.updateResolution).toHaveBeenLastCalledWith(10, { voteMode: null });
    render();
    const casting = el.querySelectorAll('.rb-resolution select')[2] as HTMLSelectElement;
    casting.value = '';
    casting.dispatchEvent(new Event('change'));
    expect(service.updateResolution).toHaveBeenLastCalledWith(10, { castingVote: null });
    component.setCastingVote(resolution(), 'against');
    expect(service.updateResolution).toHaveBeenLastCalledWith(10, { castingVote: 'against' });
  });

  it('shows per-resolution action errors and clears them on success', () => {
    const { component, service, render, el, clickTab } = setup();
    clickTab(2);
    service.updateResolution.mockImplementation(httpError(400, 'Bad'));
    component.setResolutionStatus(10, 'done');
    render();
    expect(el.querySelector('.rb-resolution .error-box')?.textContent).toContain('Bad');
    service.updateResolution.mockImplementation(httpError(500));
    component.setResolutionVoteMode(resolution(), 'secret');
    expect(component.resolutionActionError()[10]).toBe('rb.detail.actionError');
    component.setCastingVote(resolution(), 'for');
    expect(component.resolutionActionError()[10]).toBe('rb.detail.actionError');
    service.updateResolution.mockImplementation(() => of(resolution()));
    component.setResolutionVoteMode(resolution(), 'secret');
    expect(component.resolutionActionError()[10]).toBeUndefined();
  });

  it('renders read-only resolutions, plain votes and empty list for members', () => {
    const { el, clickTab, component, render } = setup({
      perms: [],
      get: () =>
        of(
          detail({
            resolutions: [
              resolution({
                voteFor: 0,
                voteAgainst: 0,
                voteNeutral: 0,
                openChoices: null,
                assignedTo: null,
                task: null,
                dueDate: null,
              }),
            ],
          }),
        ),
    });
    clickTab(2);
    expect(el.querySelector('.rb-resolution .status-pill')).not.toBeNull();
    expect(el.querySelector('.rb-resolution-modes')).toBeNull();
    expect(el.querySelector('.rb-resolution-meta')).toBeNull();
    component.meeting.set(detail({ resolutions: [] }));
    render();
    expect(el.querySelector('.rb-empty')).not.toBeNull();
  });

  it('renders untied votes for vote recorders without casting select', () => {
    const { el, clickTab } = setup({
      perms: ['vote_record.manage'],
      get: () =>
        of(detail({ resolutions: [resolution({ voteFor: 4, voteAgainst: 1, castingVote: null, castingNote: null })] })),
    });
    clickTab(2);
    expect(el.querySelectorAll('.rb-resolution-modes select').length).toBe(1);
    expect(el.querySelector('.rb-casting-note')).toBeNull();
  });

  it('renders recordings, uploads and downloads files', () => {
    const createUrl = vi.fn(() => 'blob:y');
    Object.assign(URL, { createObjectURL: createUrl, revokeObjectURL: vi.fn() });
    vi.spyOn(HTMLAnchorElement.prototype, 'click').mockImplementation(() => undefined);
    const { el, clickTab, service, component, render } = setup();
    clickTab(3);
    expect(el.querySelectorAll('.rb-recording').length).toBe(2);
    const input = el.querySelector('.rb-upload-input') as HTMLInputElement;
    const file = new File(['a'], 'a.mp3');
    Object.defineProperty(input, 'files', { value: [file], configurable: true });
    input.dispatchEvent(new Event('change'));
    render();
    expect(service.uploadRecording).toHaveBeenCalledWith(1, file);
    expect(component.meeting()?.recordings.length).toBe(3);

    (el.querySelector('.rb-recording button') as HTMLButtonElement).click();
    expect(createUrl).toHaveBeenCalled();

    service.downloadRecording.mockImplementation(() => throwError(() => new Error('x')));
    component.downloadRecording(recording());
    service.uploadRecording.mockImplementation(httpError(413, 'Too big'));
    component.uploadFile(file);
    component.uploadBusy.set(true);
    render();
    expect(el.querySelector('.rb-section .error-box')?.textContent).toContain('Too big');
    expect(el.querySelector('.rb-upload-label .spinner')).not.toBeNull();
    service.uploadRecording.mockImplementation(httpError(500));
    component.uploadFile(file);
    expect(component.uploadError()).toBe('rb.recordings.uploadError');
  });

  it('ignores an empty file selection and shows empty recordings', () => {
    const { el, clickTab, service, component, render } = setup({ perms: [] });
    clickTab(3);
    component.onFileSelected({ target: { files: [], value: 'x' } } as unknown as Event);
    expect(service.uploadRecording).not.toHaveBeenCalled();
    component.meeting.set(detail({ recordings: [] }));
    render();
    expect(el.querySelector('.rb-empty-inline')).not.toBeNull();
    expect(el.querySelector('.rb-upload-label')).toBeNull();
  });
});
