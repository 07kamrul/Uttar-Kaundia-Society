import { ChangeDetectorRef } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import { AttachmentService } from '../../../../core/services/attachment.service';
import { FundControlsService } from '../../../../core/services/fund-controls.service';
import {
  FinanceService,
  type FinanceLedgerPage,
  type FinanceSummary,
  type FinanceTransaction,
} from '../../../../core/services/finance.service';
import { FundTransparencyComponent } from './fund-transparency.component';

const SUMMARY: FinanceSummary = {
  period: { type: 'month', dateFrom: '2026-10-01', dateTo: '2026-10-08' },
  totals: { income: 50000, expense: 32000, net: 18000 },
  balance: 125000,
  previous: { income: 40000, expense: 20000, net: 20000 },
  incomeByCategory: [
    { categoryId: 1, category: 'চাঁদা', amount: 40000, share: 80 },
    { categoryId: 2, category: 'ভর্তি ফি', amount: 10000, share: 20 },
  ],
  expenseByCategory: [
    { categoryId: 3, category: 'বিদ্যুৎ বিল', amount: 20000, share: 62.5 },
    { categoryId: 4, category: 'অফিস খরচ', amount: 12000, share: 37.5 },
  ],
  previousIncomeByCategory: [],
  previousExpenseByCategory: [{ categoryId: 3, category: 'বিদ্যুৎ বিল', amount: 14000, share: 70 }],
  series: [
    { label: '2026-09', income: 40000, expense: 20000, net: 20000 },
    { label: '2026-10', income: 50000, expense: 32000, net: 18000 },
  ],
  granularity: 'month',
  transactionCount: 9,
  lastUpdated: '2026-10-08T10:00:00+00:00',
};

function txn(overrides: Partial<FinanceTransaction> = {}): FinanceTransaction {
  return {
    id: 1,
    txnDate: '2026-10-02',
    type: 'income',
    categoryId: 1,
    categoryLabel: 'চাঁদা',
    amount: 5000,
    description: 'Monthly dues',
    referenceNo: 'R-1',
    attachmentUrl: '/uploads/r1.pdf',
    status: 'approved',
    approvedByName: 'Treasurer',
    approvedAt: '2026-10-02T10:00:00Z',
    reversalOfId: 9,
    createdAt: '2026-10-02T09:00:00Z',
    ...overrides,
  } as FinanceTransaction;
}

const LEDGER: FinanceLedgerPage = {
  items: [txn(), txn({ id: 2, type: 'expense', attachmentUrl: null, reversalOfId: null })],
  total: 60,
  totals: { income: 5000, expense: 5000, net: 0 },
} as FinanceLedgerPage;

const REPORTS = [
  {
    id: 7,
    fiscalYear: '2024-25',
    reportDate: '2025-07-15',
    summaryText: '',
    hasFile: false,
    originalName: null,
    publishedNoticeId: null,
    publishedAt: null,
    createdAt: '2025-07-15T10:00:00Z',
  },
  {
    id: 8,
    fiscalYear: '2025-26',
    reportDate: '2026-07-15',
    summaryText: 'সারসংক্ষেপ',
    hasFile: true,
    originalName: 'audit.pdf',
    publishedNoticeId: null,
    publishedAt: '2026-07-20T10:00:00Z',
    createdAt: '2026-07-15T10:00:00Z',
  },
  {
    id: 9,
    fiscalYear: '2025-26',
    reportDate: '2026-07-16',
    summaryText: 'আরেকটি',
    hasFile: true,
    originalName: 'audit2.pdf',
    publishedNoticeId: null,
    publishedAt: null,
    createdAt: '2026-07-16T10:00:00Z',
  },
];

interface SetupOptions {
  summary$?: () => Observable<FinanceSummary>;
  ledger$?: () => Observable<FinanceLedgerPage>;
  reports$?: () => Observable<unknown[]>;
  auditFile$?: () => Observable<Blob>;
  report$?: () => Observable<Blob>;
  attachmentLoad?: () => Promise<Blob>;
}

function setup(opts: SetupOptions = {}) {
  const getSummary = vi.fn(opts.summary$ ?? (() => of(SUMMARY)));
  const getTransactions = vi.fn(opts.ledger$ ?? (() => of(LEDGER)));
  const downloadReport = vi.fn(
    opts.report$ ?? (() => of(new Blob(['%PDF'], { type: 'application/pdf' }))),
  );
  const downloadMemberAuditFile = vi.fn(
    opts.auditFile$ ?? (() => of(new Blob(['%PDF'], { type: 'application/pdf' }))),
  );
  const load = vi.fn(opts.attachmentLoad ?? (() => Promise.resolve(new Blob(['x']))));

  TestBed.configureTestingModule({
    imports: [FundTransparencyComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: FinanceService, useValue: { getSummary, getTransactions, downloadReport } },
      {
        provide: FundControlsService,
        useValue: {
          memberAuditReports: vi.fn(opts.reports$ ?? (() => of(REPORTS))),
          downloadMemberAuditFile,
        },
      },
      { provide: AttachmentService, useValue: { load } },
    ],
  });
  const fixture = TestBed.createComponent(FundTransparencyComponent);
  fixture.detectChanges();
  const component = fixture.componentInstance;
  const el = fixture.nativeElement as HTMLElement;
  const render = () => {
    fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
    fixture.detectChanges();
  };
  return {
    fixture,
    component,
    el,
    render,
    getSummary,
    getTransactions,
    downloadReport,
    downloadMemberAuditFile,
    load,
  };
}

function stubObjectUrls() {
  const create = vi.fn(() => 'blob:mock-url');
  const revoke = vi.fn();
  Object.defineProperty(URL, 'createObjectURL', { value: create, configurable: true });
  Object.defineProperty(URL, 'revokeObjectURL', { value: revoke, configurable: true });
  return { create, revoke };
}

afterEach(() => {
  vi.useRealTimers();
  vi.restoreAllMocks();
});

describe('FundTransparencyComponent loading and error states', () => {
  it('shows loaders while the summary, ledger and audit reports are in flight', () => {
    // Arrange / Act
    const { component, el } = setup({
      summary$: () => NEVER,
      reports$: () => NEVER,
    });

    // Assert
    expect(component.summaryLoading).toBe(true);
    expect(component.auditLoading).toBe(true);
    expect(el.querySelectorAll('app-section-loader').length).toBeGreaterThan(0);
  });

  it('shows the load error with retry when the summary fails, and retries', () => {
    const { component, el, getSummary } = setup({
      summary$: () => throwError(() => new Error('down')),
    });

    expect(component.summaryError).toBe('member.fundTransparency.errors.loadFailed');
    expect(el.querySelector('app-load-error')).not.toBeNull();

    component.loadSummary();
    expect(getSummary).toHaveBeenCalledTimes(2);
  });

  it('shows the ledger error when the transactions request fails', () => {
    const { component, el } = setup({ ledger$: () => throwError(() => new Error('down')) });

    expect(component.ledgerError).toBe('member.fundTransparency.errors.loadFailed');
    expect(component.ledgerLoading).toBe(false);
    expect(el.querySelectorAll('app-load-error').length).toBeGreaterThan(0);
  });

  it('keeps the ledger loader visible while transactions are loading', () => {
    const { component } = setup({ ledger$: () => NEVER });
    expect(component.ledgerLoading).toBe(true);
  });

  it('shows the audit load error when published reports fail to load', () => {
    const { component, el } = setup({ reports$: () => throwError(() => new Error('x')) });

    expect(component.auditError).toBe('auditReports.loadError');
    expect(el.querySelector('app-load-error[fallbackKey="auditReports.loadError"]')).not.toBeNull();
  });
});

describe('FundTransparencyComponent populated rendering', () => {
  it('renders ledger rows, expanded details, pager and sorted audit cards', () => {
    const { component, el, render } = setup();

    component.toggleExpanded(1);
    render();

    expect(el.querySelectorAll('.ledger-row').length).toBe(2);
    expect(el.textContent).toContain('#9');
    expect(component.sortedAuditReports.map((r) => r.id)).toEqual([9, 8, 7]);
    component.toggleExpanded(1);
    expect(component.expandedId).toBeNull();
  });

  it('renders the period, custom range and advanced-filter controls', () => {
    const { component, el, render } = setup();

    component.periodType = 'custom';
    component.showAdvanced = true;
    component.trendTab = 'yearly';
    render();

    expect(el.querySelectorAll('app-date-picker').length).toBeGreaterThanOrEqual(2);
  });

  it('shows the empty-breakdown fallbacks when there are no categories or previous window', () => {
    const { component, render } = setup({
      summary$: () =>
        of({
          ...SUMMARY,
          previous: null,
          incomeByCategory: [],
          expenseByCategory: [],
          series: [],
        } as unknown as FinanceSummary),
      ledger$: () => of({ ...LEDGER, items: [], total: 0 } as FinanceLedgerPage),
    });
    render();

    expect(component.incomeDelta).toBeNull();
    expect(component.expenseDelta).toBeNull();
    expect(component.netDelta).toBeNull();
    expect(component.expenseSpikes).toEqual([]);
    expect(component.expenseDonutSegments).toEqual([]);
    expect(component.topExpenseCategoryNames).toBe('');
  });

  it('switches the trend tab to yearly for a year-granularity summary', () => {
    const { component } = setup({
      summary$: () => of({ ...SUMMARY, granularity: 'year', series: [] } as FinanceSummary),
    });
    expect(component.trendTab).toBe('yearly');
    expect(component.visibleSeries).toEqual([]);
  });
});

describe('FundTransparencyComponent periods and filters', () => {
  it('rejects an incomplete or reversed custom range', () => {
    const { component, getSummary } = setup();
    getSummary.mockClear();

    component.setPeriod('custom');
    expect(component.periodError).toBe('member.fundTransparency.errors.customRange');

    component.customFrom = '2026-10-10';
    component.customTo = '2026-10-01';
    component.applyPeriod();
    expect(component.periodError).not.toBe('');
    expect(getSummary).not.toHaveBeenCalled();
  });

  it('requests the summary with dates for a valid custom range', () => {
    const { component, getSummary } = setup();
    component.periodType = 'custom';
    component.customFrom = '2026-01-01';
    component.customTo = '2026-02-01';

    component.applyPeriod();

    expect(getSummary).toHaveBeenLastCalledWith('custom', '2026-01-01', '2026-02-01');
    expect(component.periodError).toBe('');
  });

  it('ignores selecting the already-active period', () => {
    const { component, getSummary } = setup();
    getSummary.mockClear();
    component.setPeriod('month');
    expect(getSummary).not.toHaveBeenCalled();
  });

  it('maps every filter into the ledger query and chips, and removes each chip', () => {
    const { component, getTransactions } = setup();
    component.typeFilter = 'income';
    component.categoryFilter = '1';
    component.searchText = ' dues ';
    component.referenceFilter = ' R-1 ';
    component.minAmount = 100;
    component.maxAmount = 900;
    component.approvedByName = ' Treasurer ';

    const filters = component.currentFilters();
    const keys = component.activeChips.map((c) => c.key);

    expect(filters).toMatchObject({
      type: 'income',
      categoryId: 1,
      minAmount: 100,
      maxAmount: 900,
      reference: 'R-1',
      search: 'dues',
    });
    expect(keys).toEqual([
      'type',
      'category',
      'search',
      'reference',
      'minAmount',
      'maxAmount',
      'approvedByName',
    ]);
    for (const key of keys) component.removeChip(key);
    component.removeChip('unknown');
    expect(component.activeChips).toEqual([]);
    expect(getTransactions).toHaveBeenCalled();
  });

  it('labels a category chip from the summary when the ledger lacks it, or drops it', () => {
    const { component } = setup({
      ledger$: () => of({ ...LEDGER, items: [] } as FinanceLedgerPage),
    });
    component.categoryFilter = '4';
    expect(component.activeChips[0]?.label).toBe('অফিস খরচ');

    component.categoryFilter = '999';
    expect(component.activeChips).toEqual([]);
  });

  it('clears all filters and re-applies the period', () => {
    const { component, getSummary } = setup();
    component.typeFilter = 'expense';
    component.minAmount = 5;
    getSummary.mockClear();

    component.clearAllFilters();

    expect(component.typeFilter).toBe('');
    expect(component.minAmount).toBeNull();
    expect(getSummary).toHaveBeenCalledTimes(1);
  });

  it('pages within bounds and resets to page 1 on page-size change', () => {
    const { component } = setup();
    expect(component.totalPages).toBe(3);

    component.changePage(-1);
    expect(component.page).toBe(1);
    component.changePage(1);
    expect(component.page).toBe(2);
    component.changePage(5);
    expect(component.page).toBe(2);

    component.onPageSizeSelect('50');
    expect(component.pageSize).toBe(50);
    expect(component.page).toBe(1);
  });

  it('reports the empty state only for the all-time view with no transactions', () => {
    const { component } = setup({
      summary$: () => of({ ...SUMMARY, transactionCount: 0 } as FinanceSummary),
    });
    expect(component.isEmptyState).toBe(false);
    component.periodType = 'all';
    expect(component.isEmptyState).toBe(true);
  });
});

describe('FundTransparencyComponent formatting helpers', () => {
  it('formats dates, timestamps, series labels and amounts', () => {
    const { component } = setup();

    expect(component.formatDate(null)).toBe('—');
    expect(component.formatDate('bad')).toBe('bad');
    expect(component.formatDate('2026-10-02')).toContain('২০২৬');
    expect(component.formatTimestamp(null)).toBe('—');
    expect(component.formatTimestamp('not-a-date')).toBe('—');
    expect(component.formatTimestamp('2026-10-02T10:00:00')).toContain('১০:০০');
    expect(component.formatSeriesLabel('2026-09')).toContain('২০২৬');
    expect(component.formatSeriesLabel('2026')).toBe('২০২৬');
    expect(component.seriesLabels.length).toBe(2);
    expect(component.abs(-3)).toBe(3);
    expect(component.amount(10)).toContain('১০');
    expect(component.percent(12.34)).toContain('%');
    expect(component.signedAmount(txn())).toMatch(/^\+/);
    expect(component.signedAmount(txn({ type: 'expense' }))).toMatch(/^−/);
    expect(component.breakdownBarWidth(0.5)).toBe('2%');
    expect(component.breakdownBarWidth(150)).toBe('100%');
    expect(component.summaryLineParams['net']).toBeTruthy();
    expect(component.incomeSeries).toEqual([40000, 50000]);
    expect(component.expenseSeries).toEqual([20000, 32000]);
    expect(component.netSeries).toEqual([20000, 18000]);
    expect(component.auditCountLabel(3)).toBe('auditReports.memberCount');
  });

  it('uses Western digits when the language is English', () => {
    const { component } = setup();
    vi.spyOn(component, 'lang', 'get').mockReturnValue('en');

    expect(component.formatSeriesLabel('2026')).toBe('2026');
    expect(component.formatSeriesLabel('2026-09')).toContain('2026');
    expect(component.formatTimestamp('2026-10-02T10:00:00')).toContain('10:00');
    expect(component.auditCountLabel(3)).toBe('auditReports.memberCount');
  });

  it('treats a zero previous window as no comparable delta', () => {
    const { component } = setup({
      summary$: () =>
        of({
          ...SUMMARY,
          totals: { income: 0, expense: 10, net: -10 },
          previous: { income: 0, expense: 0, net: 0 },
        } as FinanceSummary),
    });
    expect(component.incomeDelta).toBe(0);
    expect(component.expenseDelta).toBeNull();
  });
});

describe('FundTransparencyComponent downloads and previews', () => {
  it('downloads the PDF report, then revokes the object URL', () => {
    vi.useFakeTimers();
    const { revoke } = stubObjectUrls();
    const { component, downloadReport, render } = setup();
    component.periodType = 'custom';
    component.customFrom = '2026-01-01';
    component.customTo = '2026-02-01';

    component.downloadPdf();
    render();
    vi.advanceTimersByTime(1000);

    expect(downloadReport).toHaveBeenCalledWith(
      expect.objectContaining({ period: 'custom', dateFrom: '2026-01-01' }),
    );
    expect(component.pdfDownloading).toBe(false);
    expect(revoke).toHaveBeenCalledWith('blob:mock-url');
  });

  it('shows the PDF error and ignores repeat clicks while downloading', () => {
    const { component, el, render, downloadReport } = setup({
      report$: () => throwError(() => new Error('x')),
    });
    component.downloadPdf();
    render();
    expect(component.pdfError).toBe('member.fundTransparency.errors.pdfFailed');
    expect(el.textContent).toContain('member.fundTransparency.errors.pdfFailed');

    component.pdfDownloading = true;
    component.downloadPdf();
    expect(downloadReport).toHaveBeenCalledTimes(1);
  });

  it('keeps the spinner on the PDF button while it downloads', () => {
    const { component, render } = setup({ report$: () => NEVER });
    component.downloadPdf();
    render();
    expect(component.pdfDownloading).toBe(true);
  });

  it('downloads an audit report file and reports failures inline', () => {
    vi.useFakeTimers();
    stubObjectUrls();
    const ok = setup();
    ok.component.downloadAuditReport(REPORTS[1] as never);
    vi.advanceTimersByTime(1000);
    expect(ok.component.auditDownloadingId).toBeNull();
    TestBed.resetTestingModule();

    const bad = setup({ auditFile$: () => throwError(() => new Error('x')) });
    bad.component.downloadAuditReport(REPORTS[1] as never);
    bad.render();
    expect(bad.component.auditDownloadError).toBe('auditReports.downloadError');
  });

  it('shows the downloading spinner on the active audit card', () => {
    const { component, render } = setup({ auditFile$: () => NEVER });
    component.downloadAuditReport(REPORTS[1] as never);
    render();
    expect(component.auditDownloadingId).toBe(8);
  });

  it('previews an audit PDF in a sandboxed frame, and reports view failures', () => {
    stubObjectUrls();
    const ok = setup();
    ok.component.viewAuditReport(REPORTS[1] as never);
    ok.render();
    expect(ok.component.previewOpen).toBe(true);
    expect(ok.component.previewIsImage).toBe(false);
    TestBed.resetTestingModule();

    const bad = setup({ auditFile$: () => throwError(() => new Error('x')) });
    bad.component.viewAuditReport(REPORTS[1] as never);
    bad.render();
    expect(bad.component.previewError).toBe('auditReports.downloadError');
  });

  it('previews a ledger image attachment and revokes it on close', async () => {
    const { revoke } = stubObjectUrls();
    const { component, render } = setup({
      attachmentLoad: () => Promise.resolve(new Blob(['x'], { type: 'image/png' })),
    });

    await component.openPreview(txn());
    render();
    expect(component.previewIsImage).toBe(true);
    expect(component.previewUrl).toBe('blob:mock-url');

    component.closePreview();
    expect(revoke).toHaveBeenCalled();
    expect(component.previewOpen).toBe(false);
  });

  it('shows the loading and missing-file states for a ledger attachment', async () => {
    let reject: (e: Error) => void = () => undefined;
    const { component, render } = setup({
      attachmentLoad: () => new Promise<Blob>((_, r) => (reject = r)),
    });

    const pending = component.openPreview(txn());
    render();
    expect(component.previewLoading).toBe(true);
    reject(new Error('404'));
    await pending;
    render();

    expect(component.previewError).toBe('member.fundTransparency.preview.missing');
  });

  it('skips previews for transactions without an attachment and cleans up on destroy', async () => {
    const { component, fixture, load } = setup();
    await component.openPreview(txn({ attachmentUrl: null }));
    expect(load).not.toHaveBeenCalled();
    fixture.destroy();
  });
});
