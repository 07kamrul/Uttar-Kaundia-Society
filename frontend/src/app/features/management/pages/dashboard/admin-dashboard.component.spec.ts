import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { vi } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import { SocietyCostService } from '../../../../core/services/society-cost.service';
import type { SocietyCostSummary } from '../../../../core/services/society-cost.service';
import { FinanceService } from '../../../../core/services/finance.service';
import type { FinanceOverview } from '../../../../core/services/finance.service';
import { FundControlsService } from '../../../../core/services/fund-controls.service';
import type { AuditReminder } from '../../../../core/services/fund-controls.service';
import type { SubmissionSummary } from '../../../../core/models/admin.model';
import { AdminDashboardComponent } from './admin-dashboard.component';

const pendingSubmissions: SubmissionSummary[] = [
  {
    id: '12',
    fullName: 'Rahim Uddin',
    mobile: '01712345678',
    status: 'pending',
    createdAt: '2026-03-05T10:00:00+06:00',
  },
];

const costSummary: SocietyCostSummary = {
  totalAmount: 1000,
  societyFundTotal: 600,
  memberBilledTotal: 400,
  outstandingTotal: 100,
  collectedTotal: 300,
  byCategory: [
    { category: 'Roads', total: '500' },
    { category: 'Drainage', total: '250' },
  ],
};

const financeOverview: FinanceOverview = {
  pendingCount: 2,
  monthIncome: 5000,
  monthExpense: 1200,
  monthNet: 3800,
  balance: 42000,
  recent: [],
};

const auditReminder: AuditReminder = {
  fiscalYear: '2025-26',
  currentFyReportExists: false,
  reminderWindowActive: true,
};

describe('AdminDashboardComponent', () => {
  function setup(options: { canManage?: boolean } = {}) {
    const canManage = options.canManage ?? true;
    const listSubmissions = vi.fn(() => of(pendingSubmissions));
    const getSummary = vi.fn(() => of(costSummary));
    const overview = vi.fn(() => of(financeOverview));
    const auditReminderFn = vi.fn(() => of(auditReminder));

    TestBed.configureTestingModule({
      imports: [AdminDashboardComponent],
      providers: [
        provideRouter([]),
        provideTranslateService(),
        { provide: AdminService, useValue: { listSubmissions } },
        { provide: SocietyCostService, useValue: { getSummary } },
        { provide: FinanceService, useValue: { overview } },
        { provide: FundControlsService, useValue: { auditReminder: auditReminderFn } },
        {
          provide: AuthService,
          useValue: {
            hasPermission: (key: string) =>
              canManage && ['manage_costs', 'manage_finance'].includes(key),
            hasAnyPermission: (keys: string[]) => canManage && keys.length > 0,
          },
        },
      ],
    });

    const fixture = TestBed.createComponent(AdminDashboardComponent);
    fixture.detectChanges();
    return { fixture, listSubmissions, getSummary, overview, auditReminder: auditReminderFn };
  }

  it('loads pending submissions on init', () => {
    const { fixture, listSubmissions } = setup();
    expect(listSubmissions).toHaveBeenCalledWith('pending');
    expect(fixture.componentInstance.pending).toEqual(pendingSubmissions);
    expect(fixture.componentInstance.loading).toBe(false);
    expect(fixture.componentInstance.error).toBe('');
  });

  it('shows a translated error and clears loading when the submissions fail', () => {
    const listSubmissions = vi.fn(() => throwError(() => new Error('boom')));
    TestBed.configureTestingModule({
      imports: [AdminDashboardComponent],
      providers: [
        provideRouter([]),
        provideTranslateService(),
        { provide: AdminService, useValue: { listSubmissions } },
        { provide: SocietyCostService, useValue: { getSummary: vi.fn(() => of(costSummary)) } },
        { provide: FinanceService, useValue: { overview: vi.fn(() => of(financeOverview)) } },
        {
          provide: FundControlsService,
          useValue: { auditReminder: vi.fn(() => of(auditReminder)) },
        },
        {
          provide: AuthService,
          useValue: { hasPermission: () => true, hasAnyPermission: () => true },
        },
      ],
    });
    const fixture = TestBed.createComponent(AdminDashboardComponent);
    fixture.detectChanges();
    expect(fixture.componentInstance.error).toBe('admin.dashboard.errors.loadFailed');
    expect(fixture.componentInstance.loading).toBe(false);
  });

  it('grants all widget permissions for a manager', () => {
    const { fixture, getSummary, overview, auditReminder } = setup({ canManage: true });
    expect(fixture.componentInstance.canManageCosts).toBe(true);
    expect(fixture.componentInstance.canManageFinance).toBe(true);
    expect(fixture.componentInstance.canManageAudit).toBe(true);
    expect(getSummary).toHaveBeenCalledTimes(1);
    expect(overview).toHaveBeenCalledTimes(1);
    expect(auditReminder).toHaveBeenCalledTimes(1);
  });

  it('fills the cost summary and clears its loading flag', () => {
    const { fixture } = setup({ canManage: true });
    expect(fixture.componentInstance.costSummary).toEqual(costSummary);
    expect(fixture.componentInstance.costSummaryLoading).toBe(false);
  });

  it('fills the finance overview and clears its loading flag', () => {
    const { fixture } = setup({ canManage: true });
    expect(fixture.componentInstance.financeOverview).toEqual(financeOverview);
    expect(fixture.componentInstance.financeLoading).toBe(false);
  });

  it('fills the audit reminder', () => {
    const { fixture } = setup({ canManage: true });
    expect(fixture.componentInstance.auditReminder).toEqual(auditReminder);
  });

  it('does not load cost, finance or audit widgets without permissions', () => {
    const { fixture, getSummary, overview, auditReminder } = setup({ canManage: false });
    expect(fixture.componentInstance.canManageCosts).toBe(false);
    expect(fixture.componentInstance.canManageFinance).toBe(false);
    expect(fixture.componentInstance.canManageAudit).toBe(false);
    expect(getSummary).not.toHaveBeenCalled();
    expect(overview).not.toHaveBeenCalled();
    expect(auditReminder).not.toHaveBeenCalled();
    expect(fixture.componentInstance.costSummary).toBe(null);
    expect(fixture.componentInstance.financeOverview).toBe(null);
    expect(fixture.componentInstance.auditReminder).toBe(null);
  });

  it('builds a zero-padded reference with the submission year', () => {
    const { fixture } = setup({ canManage: false });
    const submission: SubmissionSummary = {
      id: '12',
      fullName: 'Rahim Uddin',
      mobile: '01712345678',
      status: 'pending',
      createdAt: '2026-03-05T10:00:00+06:00',
    };
    expect(fixture.componentInstance.referenceFor(submission)).toBe('REF-2026-0012');
  });

  it('falls back to the current year when the submission date is unusable', () => {
    const { fixture } = setup({ canManage: false });
    const submission: SubmissionSummary = {
      id: '7',
      fullName: 'Karim Ali',
      mobile: '01812345678',
      status: 'pending',
      createdAt: 'not-a-date',
    };
    expect(fixture.componentInstance.referenceFor(submission)).toBe(
      `REF-${new Date().getFullYear()}-0007`,
    );
  });

  it('scales category bars against the largest total', () => {
    const { fixture } = setup({ canManage: true });
    fixture.componentInstance.costSummary = costSummary;
    expect(fixture.componentInstance.categoryBarWidth('500')).toBe('100%');
    expect(fixture.componentInstance.categoryBarWidth('250')).toBe('50%');
    expect(fixture.componentInstance.categoryBarWidth('abc')).toBe('0%');
  });

  it('renders a 0% bar when the quarter has no categories', () => {
    const { fixture } = setup({ canManage: true });
    fixture.componentInstance.costSummary = { ...costSummary, byCategory: [] };
    expect(fixture.componentInstance.categoryBarWidth('500')).toBe('0%');
  });

  it('formats category totals with two decimals', () => {
    const { fixture } = setup({ canManage: false });
    expect(fixture.componentInstance.formatCategoryTotal('500')).toBe('500.00');
    expect(fixture.componentInstance.formatCategoryTotal('not-a-number')).toBe('0.00');
  });

  it('formats amounts with grouping and two decimals', () => {
    const { fixture } = setup({ canManage: false });
    expect(fixture.componentInstance.formatAmount(1234567.5)).toBe('12,34,567.50');
  });
});
