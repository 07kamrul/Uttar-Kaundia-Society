import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import type { SubmissionSummary } from '../../../../core/models/admin.model';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import type { FinanceOverview } from '../../../../core/services/finance.service';
import { FinanceService } from '../../../../core/services/finance.service';
import { FundControlsService } from '../../../../core/services/fund-controls.service';
import { SocietyCostService } from '../../../../core/services/society-cost.service';
import { AdminDashboardComponent } from './admin-dashboard.component';

const pending = (id: string, overrides: Partial<SubmissionSummary> = {}): SubmissionSummary => ({
  id,
  fullName: `আবেদনকারী ${id}`,
  mobile: '01711111111',
  status: 'pending',
  createdAt: '2026-01-01T00:00:00Z',
  needsDag: false,
  propertiesCount: 2,
  ...overrides,
});

const COSTS = {
  totalAmount: 1234.5,
  societyFundTotal: 1000,
  memberBilledTotal: 800,
  outstandingTotal: 234.5,
  collectedTotal: 1000,
  byCategory: [
    { category: 'রাস্তা', total: '500' },
    { category: 'রক্ষণাবেক্ষণ', total: '250' },
  ],
};

const FINANCE: FinanceOverview = {
  pendingCount: 3,
  monthIncome: 5000,
  monthExpense: 1200,
  monthNet: 3800,
  balance: 42000,
  recent: [],
};

function render(permissions: string[] = ['manage_costs', 'manage_finance', 'fund.manage']) {
  const listSubmissions = vi.fn(() => of([pending('1'), pending('7')]));
  const getSummary = vi.fn(() => of(COSTS));
  const overview = vi.fn(() => of(FINANCE));
  const auditReminder = vi.fn(() =>
    of({ fiscalYear: '২০২৫-২৬', currentFyReportExists: false, reminderWindowActive: true }),
  );
  TestBed.configureTestingModule({
    imports: [AdminDashboardComponent],
    providers: [
      provideRouterForLinks(),
      provideTranslateService(),
      {
        provide: AuthService,
        useValue: {
          hasPermission: (k: string) => permissions.includes(k),
          hasAnyPermission: (ks: string[]) => ks.some((k) => permissions.includes(k)),
        },
      },
      { provide: AdminService, useValue: { listSubmissions } },
      { provide: SocietyCostService, useValue: { getSummary } },
      { provide: FinanceService, useValue: { overview } },
      { provide: FundControlsService, useValue: { auditReminder } },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(AdminDashboardComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return { fixture, el, listSubmissions, getSummary, overview, auditReminder };
}

/** The widget links are plain routerLinks; an empty route table is enough. */
function provideRouterForLinks() {
  return provideRouter([]);
}

describe('AdminDashboardComponent', () => {
  it('lists the pending submissions with reference numbers', () => {
    const { fixture, el, listSubmissions } = render();
    expect(fixture.componentRef.instance.pending.length).toBe(2);
    expect(fixture.componentRef.instance.loading).toBe(false);
    expect(listSubmissions).toHaveBeenCalledWith('pending');
    expect(el.textContent).toContain('REF-2026-0001');
    expect(el.textContent).toContain('আবেদনকারী 7');
  });

  it('shows the cost, finance and audit widgets for the permitted admin', () => {
    const { fixture, el, getSummary, overview, auditReminder } = render();
    expect(fixture.componentRef.instance.costSummary?.totalAmount).toBe(1234.5);
    expect(fixture.componentRef.instance.financeOverview?.balance).toBe(42000);
    expect(fixture.componentRef.instance.auditReminder?.fiscalYear).toBe('২০২৫-২৬');
    expect(getSummary).toHaveBeenCalledTimes(1);
    expect(overview).toHaveBeenCalledTimes(1);
    expect(auditReminder).toHaveBeenCalledTimes(1);
    expect(el.textContent).toContain('1,234.50');
    expect(el.textContent).toContain('রাস্তা');
    expect(fixture.componentRef.instance.categoryBarWidth('500')).toBe('100%');
    expect(fixture.componentRef.instance.categoryBarWidth('250')).toBe('50%');
  });

  it('skips the widgets whose permission is missing', () => {
    const { fixture, el, getSummary, overview, auditReminder } = render([]);
    expect(fixture.componentRef.instance.canManageCosts).toBe(false);
    expect(fixture.componentRef.instance.canManageFinance).toBe(false);
    expect(fixture.componentRef.instance.canManageAudit).toBe(false);
    expect(getSummary).not.toHaveBeenCalled();
    expect(overview).not.toHaveBeenCalled();
    expect(auditReminder).not.toHaveBeenCalled();
    expect(fixture.componentRef.instance.costSummary).toBeNull();
    expect(fixture.componentRef.instance.financeLoading).toBe(false);
    expect(fixture.componentRef.instance.costSummaryLoading).toBe(false);
    expect(el.textContent).not.toContain('রাস্তা');
  });

  it('formats numbers and tolerates an empty cost quarter', () => {
    const { fixture } = render();
    expect(fixture.componentRef.instance.formatAmount(1200)).toBe('1,200.00');
    expect(fixture.componentRef.instance.formatCategoryTotal('abc')).toBe('0.00');
    fixture.componentRef.instance.costSummary = { ...COSTS, byCategory: [] };
    expect(fixture.componentRef.instance.categoryBarWidth('0')).toBe('0%');
  });

  it('shows the error box and can retry when the queue fails', () => {
    TestBed.configureTestingModule({
      imports: [AdminDashboardComponent],
      providers: [
        provideRouterForLinks(),
        provideTranslateService(),
        {
          provide: AuthService,
          useValue: { hasPermission: () => false, hasAnyPermission: () => false },
        },
        {
          provide: AdminService,
          useValue: { listSubmissions: () => throwError(() => new Error('x')) },
        },
        { provide: SocietyCostService, useValue: {} },
        { provide: FinanceService, useValue: {} },
        { provide: FundControlsService, useValue: {} },
      ],
    });
    const translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
    const fixture = TestBed.createComponent(AdminDashboardComponent);
    fixture.detectChanges();
    expect(fixture.componentRef.instance.error).toBe(
      bn['admin']['dashboard']['errors']['loadFailed'],
    );
    expect((fixture.nativeElement as HTMLElement).textContent).toContain(
      'আবেদনের তালিকা লোড করা যায়নি',
    );
  });
});
