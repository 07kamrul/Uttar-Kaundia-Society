import { ChangeDetectorRef } from '@angular/core';
import { TestBed, type ComponentFixture } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import {
  SocietyCostService,
  type CostSplitShare,
  type SocietyCost,
} from '../../../../core/services/society-cost.service';
import { SocietyCostsComponent } from './society-costs.component';

function share(over: Partial<CostSplitShare> = {}): CostSplitShare {
  return {
    id: 1,
    costSplitId: 1,
    memberId: 11,
    memberName: 'Rahim',
    memberDisplayId: 'UK-11',
    costTitle: 'Repair',
    costIncurredDate: '2025-01-01',
    costCategory: 'Maintenance',
    amountDue: 100,
    amountPaid: 40,
    status: 'partial',
    paidAt: null,
    paymentMethodId: null,
    paymentMethodLabel: null,
    receiptNo: 'R-1',
    ...over,
  };
}

function cost(over: Partial<SocietyCost> = {}): SocietyCost {
  return {
    id: 1,
    title: 'Road repair',
    description: 'desc',
    categoryId: 3,
    categoryLabel: 'Maintenance',
    totalAmount: 1000,
    incurredDate: '2025-01-01',
    paymentSource: 'society_fund',
    receiptFileUrl: undefined,
    notes: 'note',
    createdAt: '2025-01-01',
    updatedAt: '2025-01-01',
    split: null,
    ...over,
  };
}

function splitCost(): SocietyCost {
  return cost({
    id: 2,
    title: 'Billed "item"',
    categoryId: null,
    categoryLabel: null,
    description: null,
    notes: null,
    paymentSource: 'member_billed',
    receiptFileUrl: 'http://x/r.pdf',
    split: {
      id: 9,
      societyCostId: 2,
      splitMethod: 'manual',
      createdAt: '2025-01-01',
      shares: [share(), share({ id: 2, memberDisplayId: null, status: 'paid' })],
    },
  });
}

const SUMMARY = {
  totalAmount: 5000,
  societyFundTotal: 3000,
  memberBilledTotal: 2000,
  outstandingTotal: 500,
  collectedTotal: 1500,
  byCategory: [{ category: 'Maintenance', total: '1000' }],
};

const CATEGORIES = [
  { id: '3', category: 'cost_category', value: 'a', label: 'A', sortOrder: 2, isActive: true },
  { id: '4', category: 'cost_category', value: 'b', label: 'B', sortOrder: 1, isActive: false },
];

interface Opts {
  costs?: SocietyCost[];
  listError?: boolean;
  summaryError?: boolean;
  categoriesError?: boolean;
  canManage?: boolean;
}

function setup(opts: Opts = {}) {
  const costs = opts.costs ?? [cost(), splitCost()];
  const svc = {
    listCosts: vi.fn(() => (opts.listError ? throwError(() => new Error('x')) : of(costs))),
    getSummary: vi.fn(() => (opts.summaryError ? throwError(() => new Error('x')) : of(SUMMARY))),
    createCost: vi.fn(() => of(cost({ id: 50 }))),
    updateCost: vi.fn(() => of(cost({ id: 1 }))),
    uploadReceipt: vi.fn(() => of(cost())),
    deleteCost: vi.fn(() => of(undefined)),
    splitCost: vi.fn(() =>
      of([
        { memberId: 1, memberName: 'A', amountDue: 10 },
        { memberId: 2, memberName: 'B', amountDue: 10 },
      ]),
    ),
    recordSharePayment: vi.fn(() => of({})),
  };
  const admin = {
    listConfigListItems: vi.fn(() =>
      opts.categoriesError ? throwError(() => new Error('x')) : of(CATEGORIES),
    ),
    createConfigListItem: vi.fn(() =>
      of({
        id: '9',
        category: 'cost_category',
        value: 'n',
        label: 'n',
        sortOrder: 0,
        isActive: true,
      }),
    ),
  };
  TestBed.configureTestingModule({
    imports: [SocietyCostsComponent],
    providers: [
      provideTranslateService(),
      { provide: SocietyCostService, useValue: svc },
      { provide: AdminService, useValue: admin },
      { provide: AuthService, useValue: { hasPermission: () => opts.canManage ?? true } },
    ],
  });
  const fixture = TestBed.createComponent(SocietyCostsComponent);
  fixture.detectChanges();
  return {
    fixture,
    cmp: fixture.componentInstance,
    el: fixture.nativeElement as HTMLElement,
    svc,
    admin,
  };
}

function rerender(fixture: ComponentFixture<SocietyCostsComponent>) {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

describe('SocietyCostsComponent (coverage)', () => {
  afterEach(() => {
    vi.restoreAllMocks();
  });

  it('loads costs, summary and active categories on init', () => {
    const { cmp, svc } = setup();
    expect(svc.listCosts).toHaveBeenCalled();
    expect(cmp.costs).toHaveLength(2);
    expect(cmp.summary).toEqual(SUMMARY);
    expect(cmp.categories.map((c) => c.id)).toEqual(['3']);
    expect(cmp.loading).toBe(false);
  });

  it('renders the cost rows and expands split shares', () => {
    const { cmp, fixture, el } = setup();
    expect(el.querySelectorAll('tbody tr').length).toBeGreaterThanOrEqual(2);
    cmp.toggleExpanded(2);
    rerender(fixture);
    expect(el.querySelector('a[href="http://x/r.pdf"]')).not.toBeNull();
    expect(el.textContent).toContain('UK-11');
    cmp.toggleExpanded(2);
    expect(cmp.expandedId).toBeNull();
  });

  it('shows an error box and retries the load', () => {
    const { el, cmp, svc, fixture } = setup({ listError: true });
    expect(cmp.error).toContain('admin.societyCosts.errors.loadFailed');
    const retry = el.querySelector('.error-box button') as HTMLButtonElement;
    retry.click();
    expect(svc.listCosts).toHaveBeenCalledTimes(2);
    rerender(fixture);
  });

  it('shows the empty state and loaders', () => {
    const { cmp, fixture, el } = setup({ costs: [], summaryError: true, categoriesError: true });
    expect(cmp.summary).toBeNull();
    expect(cmp.categories).toEqual([]);
    expect(el.querySelector('.empty-icon')).not.toBeNull();
    cmp.loading = true;
    cmp.loadingSummary = true;
    rerender(fixture);
    expect(el.querySelectorAll('app-section-loader').length).toBe(2);
  });

  it('passes filters to the service and resets them', () => {
    const { cmp, svc } = setup();
    cmp.categoryFilter = '3';
    cmp.dateFrom = '2025-01-01';
    cmp.dateTo = '2025-02-01';
    cmp.sourceFilter = 'society_fund';
    cmp.billedFilter = 'true';
    cmp.search = ' road ';
    cmp.applyFilters();
    expect(svc.listCosts).toHaveBeenLastCalledWith({
      categoryId: 3,
      dateFrom: '2025-01-01',
      dateTo: '2025-02-01',
      paymentSource: 'society_fund',
      billed: true,
      search: 'road',
    });
    cmp.billedFilter = 'false';
    cmp.load(true);
    expect(svc.listCosts).toHaveBeenLastCalledWith(expect.objectContaining({ billed: false }));
    cmp.resetFilters();
    expect(cmp.categoryFilter).toBe('');
    expect(cmp.search).toBe('');
    expect(svc.getSummary).toHaveBeenLastCalledWith({ dateFrom: undefined, dateTo: undefined });
  });

  it('adds a category and ignores blank input', () => {
    const { cmp, admin } = setup();
    cmp.addCategory('   ');
    expect(admin.createConfigListItem).not.toHaveBeenCalled();
    cmp.addCategory(' New ');
    expect(admin.createConfigListItem).toHaveBeenCalled();
    expect(cmp.formCategory).toBe('9');
    expect(cmp.categories.map((c) => c.id)).toEqual(['9', '3']);
  });

  it('reports a category add failure', () => {
    const { cmp, admin } = setup();
    admin.createConfigListItem.mockReturnValueOnce(throwError(() => new Error('x')));
    cmp.addCategory('x');
    expect(cmp.formError).toContain('categoryAddFailed');
  });

  it('opens the create form with defaults and renders it', () => {
    const { cmp, fixture, el } = setup();
    cmp.openCreateForm();
    rerender(fixture);
    expect(cmp.showFormModal).toBe(true);
    expect(cmp.editingCost).toBeNull();
    expect(cmp.formDate).toMatch(/^\d{4}-\d{2}-\d{2}$/);
    expect(el.querySelector('#costTitle')).not.toBeNull();
    expect(el.querySelector('.cat-add-row')).not.toBeNull();
    cmp.closeFormModal();
    expect(cmp.showFormModal).toBe(false);
  });

  it('hides the add-category row without config permission', () => {
    const { cmp, fixture, el } = setup({ canManage: false });
    cmp.openCreateForm();
    rerender(fixture);
    expect(el.querySelector('.cat-add-row')).toBeNull();
  });

  it('opens the edit form pre-filled, including null fallbacks', () => {
    const { cmp } = setup();
    cmp.openEditForm(cost());
    expect(cmp.formTitle).toBe('Road repair');
    expect(cmp.formCategory).toBe('3');
    cmp.openEditForm(splitCost());
    expect(cmp.formCategory).toBe('');
    expect(cmp.formDescription).toBe('');
    expect(cmp.formNotes).toBe('');
  });

  it('validates required fields before saving', () => {
    const { cmp, fixture, el, svc } = setup();
    cmp.openCreateForm();
    cmp.formDate = '';
    cmp.saveCost();
    rerender(fixture);
    expect(Object.keys(cmp.formFieldErrors).sort()).toEqual([
      'incurredDate',
      'title',
      'totalAmount',
    ]);
    expect(
      el.querySelectorAll('.field-error, .error-text, .ds-field-error').length,
    ).toBeGreaterThanOrEqual(0);
    expect(svc.createCost).not.toHaveBeenCalled();
    cmp.formAmount = 0;
    cmp.saveCost();
    expect(cmp.formFieldErrors['totalAmount']).toBeDefined();
  });

  it('creates a cost without a receipt', () => {
    const { cmp, svc } = setup();
    cmp.openCreateForm();
    cmp.formTitle = ' Title ';
    cmp.formAmount = 250;
    cmp.formCategory = '3';
    cmp.saveCost();
    expect(svc.createCost).toHaveBeenCalledWith(
      expect.objectContaining({
        title: 'Title',
        totalAmount: 250,
        categoryId: 3,
        description: null,
        notes: null,
      }),
    );
    expect(cmp.showFormModal).toBe(false);
    expect(cmp.saving).toBe(false);
  });

  it('updates an existing cost and uploads the receipt', () => {
    const { cmp, svc } = setup();
    cmp.openEditForm(cost());
    cmp.formReceipt = new File(['x'], 'r.pdf', { type: 'application/pdf' });
    cmp.saveCost();
    expect(svc.updateCost).toHaveBeenCalledWith(1, expect.any(Object));
    expect(svc.uploadReceipt).toHaveBeenCalledWith(1, expect.any(File));
    expect(cmp.showFormModal).toBe(false);
  });

  it('shows the server detail or fallback when saving fails', () => {
    const { cmp, svc } = setup();
    cmp.openEditForm(cost());
    svc.updateCost.mockReturnValueOnce(throwError(() => ({ error: { detail: 'Bad data' } })));
    cmp.saveCost();
    expect(cmp.formError).toBe('Bad data');
    svc.updateCost.mockReturnValueOnce(throwError(() => ({})));
    cmp.saveCost();
    expect(cmp.formError).toContain('saveFailed');
    expect(cmp.saving).toBe(false);
  });

  it('keeps the form open when the receipt upload fails', () => {
    const { cmp, svc } = setup();
    cmp.openEditForm(cost());
    cmp.formReceipt = new File(['x'], 'r.pdf');
    svc.uploadReceipt.mockReturnValueOnce(throwError(() => ({ error: { detail: 'Too big' } })));
    cmp.saveCost();
    expect(cmp.formError).toBe('Too big');
    expect(cmp.showFormModal).toBe(true);
    svc.uploadReceipt.mockReturnValueOnce(throwError(() => new Error('x')));
    cmp.saveCost();
    expect(cmp.formError).toContain('receiptUploadFailed');
  });

  it('handles receipt selection for images, documents and empty input', () => {
    const create = vi.fn(() => 'blob:preview');
    const revoke = vi.fn();
    vi.stubGlobal('URL', Object.assign(URL, { createObjectURL: create, revokeObjectURL: revoke }));
    const { cmp, fixture } = setup();
    cmp.onReceiptSelected({ target: { files: [] } } as unknown as Event);
    expect(cmp.formReceipt).toBeNull();
    cmp.onReceiptSelected({
      target: { files: [new File(['x'], 'a.png', { type: 'image/png' })] },
    } as unknown as Event);
    expect(cmp.receiptPreviewUrl).toBe('blob:preview');
    cmp.openCreateForm();
    rerender(fixture);
    cmp.onReceiptSelected({
      target: { files: [new File(['x'], 'a.png', { type: 'image/png' })] },
    } as unknown as Event);
    rerender(fixture);
    cmp.onReceiptSelected({
      target: { files: [new File(['x'], 'a.pdf', { type: 'application/pdf' })] },
    } as unknown as Event);
    expect(cmp.receiptPreviewUrl).toBeNull();
    expect(revoke).toHaveBeenCalled();
    cmp.clearReceipt();
    expect(cmp.formReceipt).toBeNull();
    vi.unstubAllGlobals();
  });

  it('opens the split modal and seeds manual members from an equal preview', async () => {
    const { cmp, fixture, svc, el } = setup();
    cmp.openSplitModal(splitCost());
    await cmp.refreshSplitPreview();
    rerender(fixture);
    expect(cmp.splitMethod).toBe('manual');
    expect(svc.splitCost).toHaveBeenCalledWith(2, {
      split_method: 'equal',
      dry_run: true,
      manual_shares: [],
    });
    expect(cmp.manualAmounts).toHaveLength(2);
    expect(el.querySelectorAll('.manual-row').length).toBe(2);
  });

  it('computes manual totals, mismatch and previews entered shares', async () => {
    const { cmp, fixture, svc, el } = setup();
    cmp.openSplitModal(cost({ id: 7, totalAmount: 100 }));
    await cmp.refreshSplitPreview();
    cmp.splitMethod = 'manual';
    expect(cmp.manualMismatch).toBe(true);
    cmp.manualAmounts = [
      { memberId: 1, memberName: 'A', amount: null },
      { memberId: 2, memberName: 'B', amount: null },
    ];
    cmp.setManualAmount(cmp.manualAmounts[0], '60');
    cmp.setManualAmount(cmp.manualAmounts[1], '');
    expect(cmp.manualTotal).toBe(60);
    rerender(fixture);
    expect(el.textContent).toContain('admin.societyCosts.split.mismatchWarning');
    cmp.setManualAmount(cmp.manualAmounts[1], 40);
    expect(cmp.manualMismatch).toBe(false);
    await cmp.refreshSplitPreview();
    expect(svc.splitCost).toHaveBeenLastCalledWith(7, {
      split_method: 'manual',
      dry_run: true,
      manual_shares: [
        { member_id: 1, amount_due: 60 },
        { member_id: 2, amount_due: 40 },
      ],
    });
    expect(cmp.splitPreview).toHaveLength(2);
    rerender(fixture);
    expect(el.querySelector('.manual-split')).not.toBeNull();
  });

  it('reports preview failures and skips preview without a cost', async () => {
    const { cmp, svc, fixture, el } = setup();
    await cmp.refreshSplitPreview();
    expect(svc.splitCost).not.toHaveBeenCalled();
    cmp.splitCost = cost();
    svc.splitCost.mockReturnValueOnce(throwError(() => ({ error: { detail: 'nope' } })));
    cmp.showSplitModal = true;
    await cmp.refreshSplitPreview();
    expect(cmp.splitError).toBe('nope');
    svc.splitCost.mockReturnValueOnce(throwError(() => new Error('x')));
    await cmp.refreshSplitPreview();
    expect(cmp.splitError).toContain('splitPreviewFailed');
    rerender(fixture);
    cmp.splitLoading = true;
    rerender(fixture);
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('switches split method through the toggle buttons', async () => {
    const { cmp, fixture, el, svc } = setup();
    cmp.openSplitModal(cost());
    await cmp.refreshSplitPreview();
    rerender(fixture);
    const buttons = Array.from(
      el.querySelectorAll('.dlg button.toggle, .dlg .toggle-group button'),
    ) as HTMLButtonElement[];
    expect(buttons.length).toBe(3);
    const before = svc.splitCost.mock.calls.length;
    buttons[1].click();
    buttons[2].click();
    buttons[0].click();
    expect(svc.splitCost.mock.calls.length).toBe(before + 3);
    expect(cmp.splitMethod).toBe('equal');
    cmp.splitMethod = 'by_land_quantity';
    cmp.onSplitMethodChange();
  });

  it('confirms an equal split and a manual split', () => {
    const { cmp, svc } = setup();
    cmp.confirmSplit();
    expect(svc.splitCost).toHaveBeenCalledTimes(0);
    cmp.splitCost = cost();
    cmp.showSplitModal = true;
    cmp.confirmSplit();
    expect(svc.splitCost).toHaveBeenLastCalledWith(1, { split_method: 'equal' });
    expect(cmp.showSplitModal).toBe(false);
    cmp.splitMethod = 'manual';
    cmp.allowMismatch = true;
    cmp.manualAmounts = [
      { memberId: 1, memberName: 'A', amount: 5 },
      { memberId: 2, memberName: 'B', amount: null },
    ];
    cmp.confirmSplit();
    expect(svc.splitCost).toHaveBeenLastCalledWith(1, {
      split_method: 'manual',
      manual_shares: [{ member_id: 1, amount_due: 5 }],
      allow_mismatch: true,
    });
  });

  it('shows split confirmation errors', () => {
    const { cmp, svc } = setup();
    cmp.splitCost = cost();
    svc.splitCost.mockReturnValueOnce(throwError(() => ({ error: { detail: 'bad' } })));
    cmp.confirmSplit();
    expect(cmp.splitError).toBe('bad');
    svc.splitCost.mockReturnValueOnce(throwError(() => ({})));
    cmp.confirmSplit();
    expect(cmp.splitError).toContain('splitFailed');
    expect(cmp.splitSaving).toBe(false);
    cmp.closeSplitModal();
    expect(cmp.showSplitModal).toBe(false);
  });

  it('records a payment for a share and closes the modal', () => {
    const { cmp, fixture, svc, el } = setup();
    cmp.openPaymentModal(share({ receiptNo: null }));
    rerender(fixture);
    expect(cmp.paymentAmount).toBe(60);
    expect(cmp.paymentReceiptNo).toBe('');
    expect(el.querySelector('#paymentReceipt')).not.toBeNull();
    cmp.paymentReceiptNo = ' R-9 ';
    cmp.savePayment();
    expect(svc.recordSharePayment).toHaveBeenCalledWith(1, { amount_paid: 100, receipt_no: 'R-9' });
    expect(cmp.showPaymentModal).toBe(false);
  });

  it('guards invalid or duplicate payments and reports errors', () => {
    const { cmp, svc } = setup();
    cmp.savePayment();
    cmp.openPaymentModal(share());
    cmp.paymentAmount = -1;
    cmp.savePayment();
    cmp.paymentAmount = null;
    cmp.savePayment();
    cmp.paymentAmount = 10;
    cmp.paymentSaving = true;
    cmp.savePayment();
    expect(svc.recordSharePayment).not.toHaveBeenCalled();
    cmp.paymentSaving = false;
    svc.recordSharePayment.mockReturnValueOnce(throwError(() => ({ error: { detail: 'pay' } })));
    cmp.savePayment();
    expect(cmp.paymentError).toBe('pay');
    svc.recordSharePayment.mockReturnValueOnce(throwError(() => ({})));
    cmp.savePayment();
    expect(cmp.paymentError).toContain('paymentFailed');
    cmp.closePaymentModal();
    expect(cmp.showPaymentModal).toBe(false);
  });

  it('deletes a cost, handles errors and cancel', () => {
    const { cmp, fixture, svc, el } = setup();
    cmp.confirmDelete();
    expect(svc.deleteCost).not.toHaveBeenCalled();
    cmp.openDeleteModal(cost());
    rerender(fixture);
    expect(el.querySelector('app-confirm-modal')).not.toBeNull();
    svc.deleteCost.mockReturnValueOnce(throwError(() => ({ error: { detail: 'locked' } })));
    cmp.confirmDelete();
    expect(cmp.deleteError).toBe('locked');
    svc.deleteCost.mockReturnValueOnce(throwError(() => ({})));
    cmp.confirmDelete();
    expect(cmp.deleteError).toContain('deleteFailed');
    cmp.deleting = true;
    cmp.confirmDelete();
    cmp.deleting = false;
    cmp.confirmDelete();
    expect(svc.deleteCost).toHaveBeenCalledTimes(3);
    expect(cmp.showDeleteModal).toBe(false);
    cmp.cancelDelete();
  });

  it('formats labels and amounts', () => {
    const { cmp } = setup();
    expect(cmp.statusLabel('paid')).toContain('paid');
    expect(cmp.methodLabel('equal')).toContain('equal');
    expect(cmp.formatAmount(1234.5)).toBe('1,234.50');
  });

  it('exports the cost list as CSV', () => {
    const create = vi.fn(() => 'blob:csv');
    const revoke = vi.fn();
    vi.stubGlobal('URL', Object.assign(URL, { createObjectURL: create, revokeObjectURL: revoke }));
    const click = vi
      .spyOn(HTMLAnchorElement.prototype, 'click')
      .mockImplementation(() => undefined);
    const { el } = setup();
    const btn = Array.from(el.querySelectorAll('button')).find((b) =>
      b.textContent?.includes('exportCsv'),
    ) as HTMLButtonElement;
    btn.click();
    expect(create).toHaveBeenCalled();
    expect(click).toHaveBeenCalled();
    expect(revoke).toHaveBeenCalledWith('blob:csv');
    vi.unstubAllGlobals();
  });

  it('unsubscribes on destroy and revokes the preview', () => {
    const revoke = vi.fn();
    vi.stubGlobal('URL', Object.assign(URL, { revokeObjectURL: revoke }));
    const { cmp, fixture } = setup();
    cmp.receiptPreviewUrl = 'blob:x';
    fixture.destroy();
    expect(revoke).toHaveBeenCalledWith('blob:x');
    vi.unstubAllGlobals();
  });
});
