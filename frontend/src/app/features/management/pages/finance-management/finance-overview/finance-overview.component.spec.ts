import { TestBed } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import type { FinanceOverview } from '../../../../../core/services/finance.service';
import type { ArrearItem } from '../../../../../core/services/governance.service';
import { FinanceOverviewComponent } from './finance-overview.component';

const overview: FinanceOverview = {
  pendingCount: 3,
  monthIncome: 52400,
  monthExpense: 12000,
  monthNet: -400,
  balance: 210000,
  recent: [
    {
      id: 1,
      txnDate: '2026-11-02',
      type: 'income',
      categoryId: 1,
      categoryLabel: 'চাঁদা',
      amount: 600,
      description: 'নভেম্বর চাঁদা',
      referenceNo: null,
      attachmentUrl: null,
      status: 'approved',
      approvedByName: null,
      approvedAt: null,
      reversalOfId: null,
      createdAt: '2026-11-02T00:00:00Z',
      createdByName: 'Admin',
    },
  ],
};

function arrear(id: number, amount: number, inArrears = true): ArrearItem {
  return {
    member_id: id,
    full_name: `Member ${id}`,
    months_expected: 10,
    expected_amount: 1000,
    paid_amount: 1000 - amount,
    arrears_amount: amount,
    in_arrears: inArrears,
  };
}

describe('FinanceOverviewComponent (KPI cards, recent, top dues)', () => {
  function create(topDues: ArrearItem[] | null = null) {
    TestBed.configureTestingModule({ providers: [provideTranslateService()] });
    const fixture = TestBed.createComponent(FinanceOverviewComponent);
    fixture.componentRef.setInput('overview', overview);
    fixture.componentRef.setInput('arrears', topDues);
    fixture.detectChanges();
    return { fixture, el: fixture.nativeElement as HTMLElement };
  }

  it('renders the four month KPI cards from FinanceOverviewOut', () => {
    const { el } = create();
    const kpis = el.querySelectorAll('[data-kpi]');
    expect(Array.from(kpis).map((k) => k.getAttribute('data-kpi'))).toEqual([
      'monthIncome',
      'monthExpense',
      'monthNet',
      'balance',
    ]);
    expect(el.querySelector('[data-kpi="monthIncome"]')?.textContent).toContain('৫২,৪০০');
  });

  it('marks a negative net with text, not colour alone', () => {
    const { el } = create();
    const net = el.querySelector('[data-kpi="monthNet"]') as HTMLElement;
    expect(net.classList).toContain('is-negative');
    expect(net.textContent).toContain('admin.financeManagement.overview.deficit');
  });

  it('emits showPending when the pending card is pressed', () => {
    const { fixture, el } = create();
    let emitted = 0;
    fixture.componentInstance.showPending.subscribe(() => emitted++);
    (el.querySelector('[data-testid="pending-card"]') as HTMLButtonElement).click();
    expect(emitted).toBe(1);
  });

  it('lists recent transactions', () => {
    const { el } = create();
    expect(el.querySelectorAll('[data-testid="recent-row"]').length).toBe(1);
  });

  it('hides the top-dues card when arrears are not available', () => {
    const { el } = create(null);
    expect(el.querySelector('[data-testid="top-dues"]')).toBeNull();
  });

  it('shows the 5 largest arrears, largest first, skipping members not in arrears', () => {
    const { el } = create([
      arrear(1, 100),
      arrear(2, 900),
      arrear(3, 0, false),
      arrear(4, 500),
      arrear(5, 300),
      arrear(6, 700),
      arrear(7, 200),
    ]);
    const rows = Array.from(el.querySelectorAll('[data-testid="top-due-row"]'));
    expect(rows.length).toBe(5);
    expect(rows.map((r) => r.querySelector('.fo-due-name')?.textContent?.trim())).toEqual([
      'Member 2',
      'Member 6',
      'Member 4',
      'Member 5',
      'Member 7',
    ]);
  });
});
