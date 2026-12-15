import { TestBed } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import {
  SocietyCostService,
  type CostSplitShare,
} from '../../../../core/services/society-cost.service';
import { CostSharesComponent } from './cost-shares.component';

function share(overrides: Partial<CostSplitShare> = {}): CostSplitShare {
  return {
    id: 1,
    costSplitId: 1,
    memberId: 1,
    memberName: null,
    memberDisplayId: null,
    costTitle: 'Road repair',
    costIncurredDate: '2026-01-10',
    costCategory: 'infra',
    amountDue: 1000,
    amountPaid: 250,
    status: 'partial',
    paidAt: null,
    paymentMethodId: null,
    paymentMethodLabel: null,
    receiptNo: null,
    ...overrides,
  };
}

function setup(list: () => Observable<CostSplitShare[]>) {
  TestBed.configureTestingModule({
    imports: [CostSharesComponent],
    providers: [
      provideTranslateService(),
      { provide: SocietyCostService, useValue: { myCostShares: list } },
    ],
  });
  const fixture = TestBed.createComponent(CostSharesComponent);
  fixture.detectChanges();
  return { component: fixture.componentInstance, el: fixture.nativeElement as HTMLElement };
}

afterEach(() => vi.restoreAllMocks());

describe('CostSharesComponent', () => {
  it('shows the loader while loading', () => {
    const { el } = setup(() => NEVER);
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('shows the load error', () => {
    const { el } = setup(() => throwError(() => new Error('x')));
    expect(el.querySelector('.error-box')?.textContent).toContain('member.costShares.loadError');
  });

  it('shows the empty state without the outstanding card', () => {
    const { el } = setup(() => of([]));
    expect(el.querySelector('app-empty-state')).not.toBeNull();
    expect(el.querySelector('.stat-card')).toBeNull();
  });

  it('renders rows, statuses and the outstanding total', () => {
    const { el, component } = setup(() =>
      of([
        share(),
        share({ id: 2, status: 'unpaid', amountPaid: 0, costCategory: null }),
        share({ id: 3, status: 'paid', amountPaid: 1000 }),
      ]),
    );
    expect(el.querySelectorAll('tbody tr').length).toBe(3);
    expect(el.querySelectorAll('.cost-category').length).toBe(2);
    expect(el.querySelector('.status-paid')).not.toBeNull();
    expect(el.querySelector('.status-pending')).not.toBeNull();
    expect(el.querySelector('.status-due')).not.toBeNull();
    expect(component.outstandingTotal).toBe(1750);
    expect(el.querySelector('.stat-card-value')?.textContent).toContain('1,750.00');
  });
});
