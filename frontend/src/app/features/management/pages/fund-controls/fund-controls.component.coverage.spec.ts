import { TestBed, type ComponentFixture } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, of, throwError } from 'rxjs';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import {
  FundControlsService,
  type AuditReport,
  type BankSignatory,
  type FundControlsSettings,
  type WelfareFundRequest,
} from '../../../../core/services/fund-controls.service';
import { FundControlsComponent } from './fund-controls.component';

const ALL_PERMS = ['fund.manage', 'signatory.manage', 'audit_report.manage', 'welfare_fund.review'];

const SETTINGS = {
  expenseTwoPersonThreshold: 50000,
  thresholdIsDefault: true,
  incomeSources: [
    { key: 'donation', bn: 'দান', en: 'Donation', requires_justification: true },
    { key: 'dues', bn: 'চাঁদা', en: 'Dues', requires_justification: false },
  ],
} as unknown as FundControlsSettings;

function signatory(over: Partial<BankSignatory> = {}): BankSignatory {
  return {
    id: 1,
    memberId: 7,
    memberName: 'Rahim',
    memberDisplayId: 'UK-7',
    committeeTermId: 3,
    committeePostBn: 'সভাপতি',
    bankName: 'Sonali',
    branch: 'Main',
    accountName: 'Society',
    accountNumberMasked: '1234',
    authorityScope: 'all',
    validFrom: '2025-01-01',
    validTo: '2026-01-01',
    isActive: true,
    ...over,
  };
}

function report(over: Partial<AuditReport> = {}): AuditReport {
  return {
    id: 1,
    fiscalYear: '2025-26',
    reportDate: '2026-06-01',
    summaryText: 'Summary',
    hasFile: true,
    originalName: 'a.pdf',
    publishedNoticeId: null,
    publishedAt: null,
    createdAt: '2026-06-01',
    ...over,
  };
}

function welfare(over: Partial<WelfareFundRequest> = {}): WelfareFundRequest {
  return {
    id: 1,
    requestNo: 'WF-1',
    memberId: 7,
    memberName: 'Rahim',
    memberDisplayId: 'UK-7',
    requestType: 'medical',
    amountRequested: 1000,
    reason: 'Need help',
    status: 'submitted',
    committeeReason: null,
    approvedAmount: null,
    decidedAt: null,
    disbursedAt: null,
    transactionId: null,
    createdAt: '2026-01-01',
    ...over,
  };
}

interface Setup {
  fixture: ComponentFixture<FundControlsComponent>;
  c: FundControlsComponent;
  svc: Record<string, ReturnType<typeof vi.fn>>;
  el: HTMLElement;
}

function setup(perms: string[] = ALL_PERMS, over: Record<string, unknown> = {}): Setup {
  const svc = {
    settings: vi.fn(() => of(SETTINGS)),
    updateThreshold: vi.fn(() => of({ ...SETTINGS, expenseTwoPersonThreshold: 70000 })),
    signatories: vi.fn(() =>
      of([
        signatory(),
        signatory({
          id: 2,
          isActive: false,
          validTo: null,
          memberName: null,
          committeePostBn: null,
        }),
      ]),
    ),
    createSignatory: vi.fn(() => of(signatory())),
    updateSignatory: vi.fn(() => of(signatory())),
    deactivateSignatory: vi.fn(() => of(undefined)),
    downloadBankLetter: vi.fn(() => of(new Blob(['x']))),
    auditReports: vi.fn(() =>
      of([report(), report({ id: 2, publishedNoticeId: 9, hasFile: false, summaryText: null })]),
    ),
    uploadAuditReport: vi.fn(() => of(report())),
    updateAuditSummary: vi.fn(() => of(report())),
    publishAuditReport: vi.fn(() => of(report())),
    auditReminder: vi.fn(() =>
      of({ fiscalYear: '2025-26', currentFyReportExists: false, reminderWindowActive: true }),
    ),
    downloadAuditFile: vi.fn(() => of(new Blob(['x']))),
    welfareRequests: vi.fn(() =>
      of([
        welfare(),
        welfare({ id: 2, status: 'under_review', memberName: null }),
        welfare({ id: 3, status: 'approved' }),
        welfare({ id: 4, status: 'disbursed', committeeReason: 'ok' }),
      ]),
    ),
    startWelfareReview: vi.fn(() => of(welfare())),
    decideWelfareRequest: vi.fn(() => of(welfare())),
    disburseWelfareRequest: vi.fn(() => of(welfare())),
    ...over,
  } as Record<string, ReturnType<typeof vi.fn>>;
  const admin = {
    listMembers: vi.fn(() =>
      of([
        { id: '5', fullName: 'A', memberId: 'UK-5', status: 'approved' },
        { id: '6', fullName: 'B', memberId: 'UK-6', status: 'pending' },
      ]),
    ),
  };
  TestBed.configureTestingModule({
    imports: [FundControlsComponent],
    providers: [
      provideTranslateService(),
      { provide: FundControlsService, useValue: svc },
      { provide: AdminService, useValue: admin },
      {
        provide: AuthService,
        useValue: { hasAnyPermission: (p: string[]) => p.some((x) => perms.includes(x)) },
      },
    ],
  });
  const fixture = TestBed.createComponent(FundControlsComponent);
  fixture.detectChanges();
  return { fixture, c: fixture.componentInstance, svc, el: fixture.nativeElement as HTMLElement };
}

function show(
  s: Setup,
  tab: 'income-policy' | 'threshold' | 'signatories' | 'audit' | 'welfare',
): void {
  s.c.section.set(tab);
  s.fixture.detectChanges();
}

describe('FundControlsComponent coverage', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    TestBed.resetTestingModule();
  });

  it('loads everything on init and defaults to the first visible tab', () => {
    const s = setup();
    expect(s.svc['settings']).toHaveBeenCalled();
    expect(s.c.members()).toEqual([{ id: 5, fullName: 'A', memberId: 'UK-5' }]);
    expect(s.c.memberOptions()).toHaveLength(1);
    expect(s.c.visibleTabs()).toHaveLength(5);
    expect(s.c.section()).toBe('income-policy');
    expect(s.el.querySelectorAll('.fc-source-list li')).toHaveLength(2);
    expect(s.el.querySelector('.fc-reminder')).not.toBeNull();
    expect(s.c.lang).toBeTruthy();
    expect(typeof s.c.taka(1000)).toBe('string');
    expect(s.c.welfareTone('approved')).toBeTruthy();
  });

  it('shows only the income tab without permissions and skips guarded loads', () => {
    const s = setup([]);
    expect(s.c.visibleTabs()).toEqual(['income-policy']);
    expect(s.svc['signatories']).not.toHaveBeenCalled();
    expect(s.svc['auditReports']).not.toHaveBeenCalled();
    expect(s.svc['welfareRequests']).not.toHaveBeenCalled();
    expect(s.el.querySelector('.fc-reminder')).toBeNull();
  });

  it('hides the reminder outside the window and tolerates reminder/member errors', () => {
    const quiet = setup(ALL_PERMS, {
      auditReminder: vi.fn(() =>
        of({ fiscalYear: 'x', currentFyReportExists: true, reminderWindowActive: false }),
      ),
    });
    expect(quiet.el.querySelector('.fc-reminder')).toBeNull();
    TestBed.resetTestingModule();
    const failing = setup(ALL_PERMS, {
      auditReminder: vi.fn(() => throwError(() => new Error('x'))),
    });
    expect(failing.c.reminder()).toBeNull();
  });

  it('renders English source names when the language is not bn', () => {
    const s = setup();
    vi.spyOn(s.c, 'lang', 'get').mockReturnValue('en');
    s.c.section.set('threshold');
    s.c.section.set('income-policy');
    s.fixture.detectChanges();
    expect(s.el.textContent).toContain('Donation');
  });

  it('shows error state with retry on the income tab when settings fail', () => {
    const settings = vi
      .fn()
      .mockReturnValueOnce(throwError(() => new Error('x')))
      .mockReturnValue(of(SETTINGS));
    const s = setup(ALL_PERMS, { settings });
    expect(s.c.settingsFailed()).toBe(true);
    expect(s.el.querySelector('[role="alert"]')).not.toBeNull();
    (s.el.querySelector('.fc-load-error button') as HTMLButtonElement).click();
    s.fixture.detectChanges();
    expect(s.c.settingsFailed()).toBe(false);
    expect(s.c.thresholdInput).toBe(50000);
  });

  it('shows loading state while settings are pending', () => {
    const s = setup(ALL_PERMS, { settings: vi.fn(() => NEVER) });
    expect(s.c.settingsLoading()).toBe(true);
    expect(s.el.querySelector('app-section-loader')).not.toBeNull();
    show(s, 'threshold');
    expect(s.el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('threshold tab: failed state, retry, and rendered value with default tag', () => {
    const settings = vi
      .fn()
      .mockReturnValueOnce(throwError(() => new Error('x')))
      .mockReturnValue(of(SETTINGS));
    const s = setup(ALL_PERMS, { settings });
    show(s, 'threshold');
    expect(s.el.querySelector('.fc-load-error')).not.toBeNull();
    (s.el.querySelector('.fc-load-error button') as HTMLButtonElement).click();
    s.fixture.detectChanges();
    expect(s.el.querySelector('.fc-threshold-value')).not.toBeNull();
    expect(s.el.querySelector('.fc-threshold-value .ds-tag')).not.toBeNull();
    expect(s.el.querySelector('#fc-threshold')).not.toBeNull();
  });

  it('saveThreshold saves, flags saved and renders the confirmation', () => {
    const s = setup();
    show(s, 'threshold');
    s.c.thresholdInput = 70000;
    s.c.saveThreshold();
    s.fixture.detectChanges();
    expect(s.svc['updateThreshold']).toHaveBeenCalledWith(70000);
    expect(s.c.thresholdSaved).toBe(true);
    expect(s.c.settings()?.expenseTwoPersonThreshold).toBe(70000);
    expect(s.el.querySelector('.fc-saved')).not.toBeNull();
  });

  it('saveThreshold ignores empty input and reports backend or fallback errors', () => {
    const s = setup(ALL_PERMS, {
      updateThreshold: vi
        .fn()
        .mockReturnValueOnce(throwError(() => ({ error: { detail: 'Too low' } })))
        .mockReturnValueOnce(throwError(() => new Error('x'))),
    });
    s.c.thresholdInput = null;
    s.c.saveThreshold();
    expect(s.svc['updateThreshold']).not.toHaveBeenCalled();
    s.c.thresholdInput = 5;
    s.c.saveThreshold();
    expect(s.c.thresholdError).toBe('Too low');
    s.c.saveThreshold();
    expect(s.c.thresholdError).toBe('common.saveFailed');
    show(s, 'threshold');
    expect(s.el.querySelector('.field-error')).not.toBeNull();
  });

  it('saveThreshold does nothing while already saving', () => {
    const s = setup();
    s.c.thresholdInput = 5;
    s.c.thresholdSaving = true;
    s.c.saveThreshold();
    expect(s.svc['updateThreshold']).not.toHaveBeenCalled();
  });

  it('signatories tab renders rows, badges and inactive pill', () => {
    const s = setup();
    show(s, 'signatories');
    expect(s.el.querySelectorAll('tbody tr')).toHaveLength(2);
    expect(s.el.querySelectorAll('app-status-pill').length).toBeGreaterThan(0);
    expect(s.el.querySelectorAll('.btn-danger')).toHaveLength(1);
  });

  it('signatories tab shows empty, error with retry, and loading states', () => {
    const empty = setup(ALL_PERMS, { signatories: vi.fn(() => of([])) });
    show(empty, 'signatories');
    expect(empty.el.querySelector('.ds-empty')).not.toBeNull();
    TestBed.resetTestingModule();

    const signatories = vi
      .fn()
      .mockReturnValueOnce(throwError(() => new Error('x')))
      .mockReturnValue(of([signatory()]));
    const failed = setup(ALL_PERMS, { signatories });
    show(failed, 'signatories');
    expect(failed.c.sgFailed()).toBe(true);
    (failed.el.querySelector('.fc-load-error button') as HTMLButtonElement).click();
    failed.fixture.detectChanges();
    expect(failed.el.querySelectorAll('tbody tr')).toHaveLength(1);
    TestBed.resetTestingModule();

    const pending = setup(ALL_PERMS, { signatories: vi.fn(() => NEVER) });
    show(pending, 'signatories');
    expect(pending.el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('onSignatoryMemberChange takes the first id or null', () => {
    const s = setup();
    s.c.onSignatoryMemberChange([4, 5]);
    expect(s.c.sgMemberId).toBe(4);
    s.c.onSignatoryMemberChange([]);
    expect(s.c.sgMemberId).toBeNull();
  });

  it('opens the add form with defaults and the member picker', () => {
    const s = setup();
    show(s, 'signatories');
    (s.el.querySelector('.fc-section-actions .btn-primary') as HTMLButtonElement).click();
    s.fixture.detectChanges();
    expect(s.c.signatoryModalOpen).toBe(true);
    expect(s.c.editingSignatory).toBeNull();
    expect(s.el.querySelector('app-member-picker')).not.toBeNull();
    expect(s.el.querySelector('#fc-bank')).not.toBeNull();
  });

  it('opens the edit form prefilled from the row, without a member picker', () => {
    const s = setup();
    show(s, 'signatories');
    s.c.openSignatoryForm(signatory());
    s.fixture.detectChanges();
    expect(s.c.sgBank).toBe('Sonali');
    expect(s.c.sgTermId).toBe(3);
    expect(s.c.sgLast4).toBe('');
    expect(s.el.querySelector('app-member-picker')).toBeNull();
    s.c.openSignatoryForm(
      signatory({ authorityScope: null, committeeTermId: null, validTo: null }),
    );
    expect(s.c.sgScope).toBe('');
    expect(s.c.sgValidTo).toBe('');
  });

  it('closeSignatoryForm via cancel button resets the editing target', () => {
    const s = setup();
    show(s, 'signatories');
    s.c.openSignatoryForm(signatory());
    s.fixture.detectChanges();
    (s.el.querySelector('.modal-card .btn-secondary') as HTMLButtonElement).click();
    s.fixture.detectChanges();
    expect(s.c.signatoryModalOpen).toBe(false);
    expect(s.c.editingSignatory).toBeNull();
  });

  it('saveSignatory requires a member when creating', () => {
    const s = setup();
    s.c.openSignatoryForm();
    s.c.saveSignatory();
    expect(s.c.sgError).toBe('fundControls.signatories.memberRequired');
    expect(s.svc['createSignatory']).not.toHaveBeenCalled();
  });

  it('saveSignatory creates, closes the modal and reloads', () => {
    const s = setup();
    s.c.openSignatoryForm();
    s.c.sgMemberId = 5;
    s.c.sgBank = ' Sonali ';
    s.c.sgLast4 = '9876';
    s.c.sgScope = '  ';
    s.c.saveSignatory();
    expect(s.svc['createSignatory']).toHaveBeenCalledWith(
      expect.objectContaining({
        memberId: 5,
        bankName: 'Sonali',
        accountNumberLast4: '9876',
        authorityScope: null,
      }),
    );
    expect(s.c.signatoryModalOpen).toBe(false);
    expect(s.svc['signatories']).toHaveBeenCalledTimes(2);
  });

  it('saveSignatory updates and only sends last4 when typed', () => {
    const s = setup();
    s.c.openSignatoryForm(signatory());
    s.c.saveSignatory();
    expect(s.svc['updateSignatory']).toHaveBeenLastCalledWith(
      1,
      expect.not.objectContaining({ accountNumberLast4: expect.anything() }),
    );
    s.c.openSignatoryForm(signatory());
    s.c.sgLast4 = '1111';
    s.c.saveSignatory();
    expect(s.svc['updateSignatory']).toHaveBeenLastCalledWith(
      1,
      expect.objectContaining({ accountNumberLast4: '1111' }),
    );
  });

  it('saveSignatory surfaces errors and ignores calls while busy', () => {
    const s = setup(ALL_PERMS, {
      createSignatory: vi.fn(() => throwError(() => ({ error: { detail: 'Dup' } }))),
    });
    s.c.openSignatoryForm();
    s.c.sgMemberId = 5;
    s.c.saveSignatory();
    expect(s.c.sgError).toBe('Dup');
    expect(s.c.sgBusy).toBe(false);
    s.c.sgBusy = true;
    s.c.saveSignatory();
    expect(s.svc['createSignatory']).toHaveBeenCalledTimes(1);
  });

  it('submitting the signatory form through the DOM calls save', async () => {
    const s = setup();
    show(s, 'signatories');
    s.c.openSignatoryForm(signatory());
    s.fixture.detectChanges();
    s.el.querySelector('.modal-card form')!.dispatchEvent(new Event('submit'));
    s.fixture.detectChanges();
    expect(s.svc['updateSignatory']).toHaveBeenCalled();
  });

  it('askDeactivate deactivates with a trimmed reason', () => {
    const s = setup();
    vi.spyOn(window, 'prompt').mockReturnValue('  moved  ');
    s.c.askDeactivate(signatory());
    expect(s.svc['deactivateSignatory']).toHaveBeenCalledWith(1, 'moved');
  });

  it('askDeactivate does nothing when cancelled or blank', () => {
    const s = setup();
    const prompt = vi.spyOn(window, 'prompt');
    prompt.mockReturnValue(null);
    s.c.askDeactivate(signatory());
    prompt.mockReturnValue('   ');
    s.c.askDeactivate(signatory());
    expect(s.svc['deactivateSignatory']).not.toHaveBeenCalled();
  });

  it('askDeactivate sets a page error on failure', () => {
    const s = setup(ALL_PERMS, {
      deactivateSignatory: vi.fn(() => throwError(() => new Error('x'))),
    });
    vi.spyOn(window, 'prompt').mockReturnValue('why');
    s.c.askDeactivate(signatory());
    s.fixture.detectChanges();
    expect(s.c.error()).toBe('common.saveFailed');
    expect(s.el.querySelector('.error-box[role="alert"]')).not.toBeNull();
  });

  it('downloadBankLetter saves a blob and clears the busy flag', () => {
    const s = setup();
    const create = vi.fn(() => 'blob:x');
    const revoke = vi.fn();
    vi.stubGlobal('URL', Object.assign(URL, { createObjectURL: create, revokeObjectURL: revoke }));
    vi.useFakeTimers();
    s.c.downloadBankLetter();
    expect(create).toHaveBeenCalled();
    expect(s.c.letterBusy).toBe(false);
    vi.advanceTimersByTime(1500);
    expect(revoke).toHaveBeenCalledWith('blob:x');
    vi.useRealTimers();
    s.c.letterBusy = true;
    s.svc['downloadBankLetter'].mockClear();
    s.c.downloadBankLetter();
    expect(s.svc['downloadBankLetter']).not.toHaveBeenCalled();
    vi.unstubAllGlobals();
  });

  it('audit tab lists reports with published and unpublished states', () => {
    const s = setup();
    show(s, 'audit');
    expect(s.el.querySelectorAll('.fc-report')).toHaveLength(2);
    expect(s.el.querySelector('#fc-fy')).not.toBeNull();
  });

  it('audit tab shows empty, error with retry and loading states', () => {
    const empty = setup(ALL_PERMS, { auditReports: vi.fn(() => of([])) });
    show(empty, 'audit');
    expect(empty.el.querySelector('.ds-empty')).not.toBeNull();
    TestBed.resetTestingModule();

    const auditReports = vi
      .fn()
      .mockReturnValueOnce(throwError(() => new Error('x')))
      .mockReturnValue(of([report()]));
    const failed = setup(ALL_PERMS, { auditReports });
    show(failed, 'audit');
    (failed.el.querySelector('.fc-load-error button') as HTMLButtonElement).click();
    failed.fixture.detectChanges();
    expect(failed.el.querySelectorAll('.fc-report')).toHaveLength(1);
    TestBed.resetTestingModule();

    const pending = setup(ALL_PERMS, { auditReports: vi.fn(() => NEVER) });
    show(pending, 'audit');
    expect(pending.el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('onReportFile stores the selected file or null', () => {
    const s = setup();
    const file = new File(['x'], 'a.pdf');
    s.c.onReportFile({ target: { files: [file] } } as unknown as Event);
    expect(s.c.reportFile).toBe(file);
    s.c.onReportFile({ target: { files: [] } } as unknown as Event);
    expect(s.c.reportFile).toBeNull();
    s.c.onReportFile({ target: {} } as unknown as Event);
    expect(s.c.reportFile).toBeNull();
  });

  it('uploadReport requires file, fiscal year and date', () => {
    const s = setup();
    s.c.uploadReport();
    s.c.reportFile = new File(['x'], 'a.pdf');
    s.c.fyInput = '2025-26';
    s.c.uploadReport();
    expect(s.svc['uploadAuditReport']).not.toHaveBeenCalled();
  });

  it('uploadReport uploads, clears the form and reloads', () => {
    const s = setup();
    const file = new File(['x'], 'a.pdf');
    s.c.reportFile = file;
    s.c.fyInput = ' 2025-26 ';
    s.c.reportDateInput = '2026-06-01';
    s.c.summaryInput = ' note ';
    s.c.uploadReport();
    expect(s.svc['uploadAuditReport']).toHaveBeenCalledWith(file, '2025-26', '2026-06-01', 'note');
    expect(s.c.reportFile).toBeNull();
    expect(s.c.summaryInput).toBe('');
    expect(s.svc['auditReports']).toHaveBeenCalledTimes(2);
  });

  it('uploadReport omits an empty summary and reports failures', () => {
    const s = setup(ALL_PERMS, {
      uploadAuditReport: vi.fn(() => throwError(() => ({ error: { detail: 'Bad file' } }))),
    });
    s.c.reportFile = new File(['x'], 'a.pdf');
    s.c.fyInput = '2025-26';
    s.c.reportDateInput = '2026-06-01';
    s.c.uploadReport();
    expect(s.svc['uploadAuditReport']).toHaveBeenCalledWith(
      expect.anything(),
      '2025-26',
      '2026-06-01',
      undefined,
    );
    expect(s.c.reportError).toBe('Bad file');
    show(s, 'audit');
    expect(s.el.querySelector('.field-error')).not.toBeNull();
  });

  it('inline summary editing: start, cancel, save', () => {
    const s = setup();
    show(s, 'audit');
    const edit = Array.from(s.el.querySelectorAll('.fc-row-actions button')).find((b) =>
      b.textContent?.includes('auditReports.editSummary'),
    ) as HTMLButtonElement;
    edit.click();
    s.fixture.detectChanges();
    expect(s.c.editingSummaryId).toBe(1);
    expect(s.c.editingSummaryText).toBe('Summary');
    expect(s.el.querySelector('article textarea')).not.toBeNull();
    const cancel = Array.from(s.el.querySelectorAll('article .btn-secondary')).find((b) =>
      b.textContent?.includes('common.cancel'),
    ) as HTMLButtonElement;
    cancel.click();
    expect(s.c.editingSummaryId).toBeNull();
    s.c.startEditSummary(report({ summaryText: null }));
    expect(s.c.editingSummaryText).toBe('');
    s.c.saveSummary(report());
    expect(s.svc['updateAuditSummary']).toHaveBeenCalledWith(1, '');
    expect(s.c.editingSummaryId).toBeNull();
  });

  it('saveSummary, publishReport report failures and respect busy flag', () => {
    const s = setup(ALL_PERMS, {
      updateAuditSummary: vi.fn(() => throwError(() => ({ error: { detail: 'S' } }))),
      publishAuditReport: vi.fn(() => throwError(() => new Error('x'))),
    });
    s.c.saveSummary(report());
    expect(s.c.reportError).toBe('S');
    s.c.publishReport(report());
    expect(s.c.reportError).toBe('common.saveFailed');
    s.c.reportBusy = true;
    s.c.saveSummary(report());
    s.c.publishReport(report());
    expect(s.svc['updateAuditSummary']).toHaveBeenCalledTimes(1);
    expect(s.svc['publishAuditReport']).toHaveBeenCalledTimes(1);
  });

  it('publishReport reloads on success and download saves a blob', () => {
    const s = setup();
    vi.stubGlobal(
      'URL',
      Object.assign(URL, { createObjectURL: () => 'blob:y', revokeObjectURL: vi.fn() }),
    );
    s.c.publishReport(report());
    expect(s.svc['auditReports']).toHaveBeenCalledTimes(2);
    s.c.downloadReport(report());
    expect(s.svc['downloadAuditFile']).toHaveBeenCalledWith(1);
    vi.unstubAllGlobals();
  });

  it('welfare tab renders rows with status-dependent actions', () => {
    const s = setup();
    show(s, 'welfare');
    expect(s.el.querySelectorAll('tbody tr')).toHaveLength(4);
    expect(s.el.querySelectorAll('select option').length).toBe(6);
  });

  it('welfare tab shows empty, error with retry and loading states', () => {
    const empty = setup(ALL_PERMS, { welfareRequests: vi.fn(() => of([])) });
    show(empty, 'welfare');
    expect(empty.el.querySelector('.ds-empty')).not.toBeNull();
    TestBed.resetTestingModule();

    const welfareRequests = vi
      .fn()
      .mockReturnValueOnce(throwError(() => new Error('x')))
      .mockReturnValue(of([welfare()]));
    const failed = setup(ALL_PERMS, { welfareRequests });
    show(failed, 'welfare');
    expect(failed.c.welfareFailed()).toBe(true);
    (failed.el.querySelector('.fc-load-error button') as HTMLButtonElement).click();
    failed.fixture.detectChanges();
    expect(failed.el.querySelectorAll('tbody tr')).toHaveLength(1);
    TestBed.resetTestingModule();

    const pending = setup(ALL_PERMS, { welfareRequests: vi.fn(() => NEVER) });
    show(pending, 'welfare');
    expect(pending.el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('changing the status filter reloads with that status', () => {
    const s = setup();
    show(s, 'welfare');
    s.c.welfareStatusFilter = 'approved';
    s.c.loadWelfare();
    expect(s.svc['welfareRequests']).toHaveBeenLastCalledWith('approved');
    s.c.welfareStatusFilter = '';
    s.c.loadWelfare(true);
    expect(s.svc['welfareRequests']).toHaveBeenLastCalledWith(undefined);
  });

  it('startReview refreshes silently and surfaces failures', () => {
    const s = setup(ALL_PERMS, {
      startWelfareReview: vi
        .fn()
        .mockReturnValueOnce(of(welfare()))
        .mockReturnValueOnce(throwError(() => ({ error: { detail: 'No' } }))),
    });
    s.c.startReview(welfare());
    expect(s.svc['welfareRequests']).toHaveBeenCalledTimes(2);
    s.c.startReview(welfare());
    expect(s.c.error()).toBe('No');
  });

  it('disburse refreshes and surfaces failures', () => {
    const s = setup(ALL_PERMS, {
      disburseWelfareRequest: vi
        .fn()
        .mockReturnValueOnce(of(welfare()))
        .mockReturnValueOnce(throwError(() => new Error('x'))),
    });
    s.c.disburse(welfare());
    expect(s.svc['welfareRequests']).toHaveBeenCalledTimes(2);
    s.c.disburse(welfare());
    expect(s.c.error()).toBe('common.saveFailed');
  });

  it('decide modal opens prefilled, toggles fields and closes', () => {
    const s = setup();
    show(s, 'welfare');
    s.c.openDecide(welfare({ amountRequested: 2500 }));
    s.fixture.detectChanges();
    expect(s.c.approvedAmount).toBe(2500);
    expect(s.el.querySelector('#fc-approved-amount')).not.toBeNull();
    const select = s.el.querySelector('#fc-decision') as HTMLSelectElement;
    select.value = 'rejected';
    select.dispatchEvent(new Event('change'));
    s.fixture.detectChanges();
    expect(s.c.decisionKind).toBe('rejected');
    expect(s.el.querySelector('#fc-approved-amount')).toBeNull();
    (s.el.querySelector('.modal-card .btn-secondary') as HTMLButtonElement).click();
    s.fixture.detectChanges();
    expect(s.c.decideTarget).toBeNull();
    expect(s.el.querySelector('.modal-card')).toBeNull();
  });

  it('confirmDecide validates reason and amount', () => {
    const s = setup();
    s.c.confirmDecide();
    expect(s.svc['decideWelfareRequest']).not.toHaveBeenCalled();
    s.c.openDecide(welfare());
    s.c.confirmDecide();
    expect(s.c.decisionError).toBe('welfareFund.reasonRequired');
    s.c.decisionReason = 'ok';
    s.c.approvedAmount = 0;
    s.c.confirmDecide();
    expect(s.c.decisionError).toBe('welfareFund.amountRequired');
    s.c.approvedAmount = null;
    s.c.confirmDecide();
    expect(s.c.decisionError).toBe('welfareFund.amountRequired');
    expect(s.svc['decideWelfareRequest']).not.toHaveBeenCalled();
  });

  it('confirmDecide approves with an amount and closes', () => {
    const s = setup();
    s.c.openDecide(welfare());
    s.c.decisionReason = ' fine ';
    s.c.approvedAmount = 800;
    s.c.confirmDecide();
    expect(s.svc['decideWelfareRequest']).toHaveBeenCalledWith(1, 'approved', 'fine', 800);
    expect(s.c.decideTarget).toBeNull();
    expect(s.svc['welfareRequests']).toHaveBeenCalledTimes(2);
  });

  it('confirmDecide rejects without an amount and reports failures', () => {
    const s = setup(ALL_PERMS, {
      decideWelfareRequest: vi
        .fn()
        .mockReturnValueOnce(of(welfare()))
        .mockReturnValueOnce(throwError(() => ({ error: { detail: 'Nope' } }))),
    });
    s.c.openDecide(welfare());
    s.c.decisionKind = 'rejected';
    s.c.decisionReason = 'no funds';
    s.c.confirmDecide();
    expect(s.svc['decideWelfareRequest']).toHaveBeenCalledWith(
      1,
      'rejected',
      'no funds',
      undefined,
    );
    s.c.openDecide(welfare());
    s.c.decisionReason = 'x';
    s.c.confirmDecide();
    expect(s.c.decisionError).toBe('Nope');
    expect(s.c.decideBusy).toBe(false);
    s.c.decideBusy = true;
    s.c.confirmDecide();
    expect(s.svc['decideWelfareRequest']).toHaveBeenCalledTimes(2);
  });

  it('reason dialog shows the committee reason or a placeholder and closes', () => {
    const s = setup();
    show(s, 'welfare');
    s.c.showReason(welfare());
    s.fixture.detectChanges();
    expect(s.el.textContent).toContain('welfareFund.noReasonYet');
    s.c.showReason(welfare({ committeeReason: 'Approved by board' }));
    s.fixture.detectChanges();
    expect(s.el.textContent).toContain('Approved by board');
    (s.el.querySelector('.modal-card .btn-secondary') as HTMLButtonElement).click();
    s.fixture.detectChanges();
    expect(s.c.reasonView).toBeNull();
  });

  it('tab buttons switch the visible section', () => {
    const s = setup();
    const tabs = s.el.querySelectorAll<HTMLButtonElement>('[role="tab"]');
    expect(tabs).toHaveLength(5);
    tabs[4]!.click();
    s.fixture.detectChanges();
    expect(s.c.section()).toBe('welfare');
    expect(tabs[4]!.getAttribute('aria-selected')).toBe('true');
  });

  it('row action buttons in the welfare table call the handlers', () => {
    const s = setup();
    show(s, 'welfare');
    const click = (re: string): void => {
      (
        Array.from(s.el.querySelectorAll('tbody button')).find((b) =>
          b.textContent?.includes(re),
        ) as HTMLButtonElement
      ).click();
      s.fixture.detectChanges();
    };
    click('welfareFund.startReview');
    expect(s.svc['startWelfareReview']).toHaveBeenCalled();
    click('welfareFund.disburse');
    expect(s.svc['disburseWelfareRequest']).toHaveBeenCalled();
    click('welfareFund.decide');
    expect(s.c.decideTarget).not.toBeNull();
  });

  it('signatory row buttons edit and delete', () => {
    const s = setup();
    show(s, 'signatories');
    vi.spyOn(window, 'prompt').mockReturnValue('r');
    (s.el.querySelector('tbody .btn-danger') as HTMLButtonElement).click();
    expect(s.svc['deactivateSignatory']).toHaveBeenCalled();
    (s.el.querySelector('tbody .btn-secondary') as HTMLButtonElement).click();
    expect(s.c.editingSignatory?.id).toBe(1);
  });
});
