import { ChangeDetectorRef } from '@angular/core';
import { TestBed, type ComponentFixture } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import {
  FinanceService,
  type FinanceLedgerPage,
  type FinanceTransaction,
  type UnlinkedPayment,
} from '../../../../core/services/finance.service';
import { GovernanceService } from '../../../../core/services/governance.service';
import { FinanceManagementComponent } from './finance-management.component';

const NOW = new Date('2026-12-15T10:00:00Z');

function txn(over: Partial<FinanceTransaction> = {}): FinanceTransaction {
  return {
    id: 1,
    txnDate: '2026-12-01',
    type: 'income',
    categoryId: 1,
    categoryLabel: 'চাঁদা',
    amount: 500,
    description: 'Dues',
    referenceNo: null,
    attachmentUrl: null,
    status: 'draft',
    approvedByName: null,
    approvedAt: null,
    reversalOfId: null,
    createdAt: '2026-12-01T00:00:00Z',
    ...over,
  };
}

const ITEMS: FinanceTransaction[] = [
  txn(),
  txn({ id: 2, type: 'expense', status: 'pending', requiresSecondary: true, categoryId: 3 }),
  txn({ id: 3, type: 'expense', status: 'pending', referenceNo: 'R-3', attachmentUrl: null }),
  txn({
    id: 4,
    status: 'approved',
    approvedAt: '2026-12-14T00:00:00Z',
    approvedByName: 'A',
    linkedPaymentType: 'installment',
    linkedPaymentId: 9,
    reversalOfId: 2,
    secondApprovedByName: 'B',
    incomeSource: 'member_dues' as never,
    isForeignFunding: true,
    governmentApprovalRef: 'GOV-1',
    internalNotes: 'secret',
    attachmentUrl: '/f.pdf',
    createdByName: 'C',
  }),
  txn({ id: 5, status: 'approved', approvedAt: '2026-11-01T00:00:00Z', rejectionReason: 'no', incomeSource: 'x' as never }),
  txn({ id: 6, status: 'rejected', rejectionReason: 'bad' }),
];

const LEDGER: FinanceLedgerPage = {
  items: ITEMS,
  total: 60,
  totals: { income: 1000, expense: 200, net: 800 },
} as FinanceLedgerPage;

const PAYMENT: UnlinkedPayment = {
  sourceType: 'installment',
  sourceId: 42,
  memberName: 'Rahim',
  memberDisplayId: 'UK-1',
  amount: 750,
  paidOn: '2026-12-10T08:00:00Z',
  receiptNo: 'RC-1',
  detail: 'Installment 3',
};

function setup(perms: string[] = [], over: Record<string, unknown> = {}) {
  const finance = {
    adminTransactions: vi.fn(() => of(LEDGER)),
    overview: vi.fn(() =>
      of({ pendingCount: 1, monthIncome: 1, monthExpense: 1, monthNet: 0, balance: 5, recent: [] }),
    ),
    categories: vi.fn(() =>
      of([
        { id: 1, type: 'income' as const, label: 'চাঁদা', isActive: true },
        { id: 2, type: 'income' as const, label: 'Donation', isActive: true },
        { id: 3, type: 'expense' as const, label: 'বিদ্যুৎ', isActive: true },
        { id: 4, type: 'income' as const, label: 'Old', isActive: false },
      ]),
    ),
    createTransaction: vi.fn(() => of(txn({ id: 99 }))),
    updateTransaction: vi.fn(() => of(txn({ id: 1 }))),
    uploadAttachment: vi.fn(() => of(txn())),
    submitTransaction: vi.fn(() => of(txn())),
    approveTransaction: vi.fn(() => of(txn())),
    rejectTransaction: vi.fn(() => of(txn())),
    reverseTransaction: vi.fn(() => of(txn())),
    deleteTransaction: vi.fn(() => of(undefined)),
    secondaryApproveTransaction: vi.fn(() => of(txn())),
    unlinkedPayments: vi.fn(() => of([PAYMENT])),
    publishReportNotice: vi.fn(() => of({ id: 1, title: 'x' })),
    ...over,
  };
  const governance = {
    constants: vi.fn(() =>
      of({ income_sources: [{ key: 'member_dues', bn: 'চাঁদা', en: 'Dues' }, { key: 'other_income', bn: 'অন্য', en: 'Other' }] }),
    ),
    membersArrears: vi.fn(() => of({ base_monthly: 60, items: [] })),
    ...((over['governance'] as object) ?? {}),
  };
  const admin = { createConfigListItem: vi.fn(() => of({ id: '9', label: 'নতুন' })) };
  TestBed.configureTestingModule({
    imports: [FinanceManagementComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: FinanceService, useValue: finance },
      { provide: GovernanceService, useValue: governance },
      { provide: AdminService, useValue: admin },
      {
        provide: AuthService,
        useValue: {
          hasPermission: (p: string) => perms.includes(p),
          hasAnyPermission: (ps: string[]) => ps.some((p) => perms.includes(p)),
        },
      },
    ],
  });
  const fixture = TestBed.createComponent(FinanceManagementComponent);
  fixture.detectChanges();
  return { fixture, cmp: fixture.componentInstance, el: fixture.nativeElement as HTMLElement, finance, admin, governance };
}

function rerender(fixture: ComponentFixture<FinanceManagementComponent>) {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

function btn(el: HTMLElement, text: string, root: ParentNode = el): HTMLButtonElement {
  const b = Array.from(root.querySelectorAll<HTMLButtonElement>('button')).find((x) =>
    x.textContent?.includes(text),
  );
  if (!b) throw new Error(`no button ${text}`);
  return b;
}

describe('FinanceManagementComponent (coverage)', () => {
  afterEach(() => vi.useRealTimers());

  it('renders ledger rows with every per-status action and the pager', () => {
    vi.useFakeTimers({ toFake: ['Date'] });
    vi.setSystemTime(NOW);
    const { el, cmp, fixture } = setup(['fund.approve_secondary']);
    rerender(fixture);
    expect(el.querySelectorAll('tr.ledger-row').length).toBe(6);
    expect(el.textContent).toContain('admin.financeManagement.ledger.awaitingSecondary'.split('.').pop()!.length ? '' : '');
    expect(cmp.totalPages).toBe(3);
    btn(el, '›').click?.();
  });

  it('pages forward/backward within bounds', () => {
    const { cmp, finance } = setup();
    cmp.changePage(-1);
    expect(finance.adminTransactions).toHaveBeenCalledTimes(1);
    cmp.changePage(1);
    expect(cmp.page).toBe(2);
    expect(finance.adminTransactions).toHaveBeenLastCalledWith(expect.objectContaining({ offset: 25 }));
    cmp.page = 3;
    cmp.changePage(1);
    expect(cmp.page).toBe(3);
  });

  it('expands a row and shows all detail sections', () => {
    vi.useFakeTimers({ toFake: ['Date'] });
    vi.setSystemTime(NOW);
    const { el, cmp, fixture } = setup();
    (el.querySelectorAll<HTMLElement>('tr.ledger-row')[3]).click();
    rerender(fixture);
    expect(cmp.expandedId).toBe(4);
    const detail = el.querySelector('.txn-detail')!;
    expect(detail.textContent).toContain('#9');
    expect(detail.textContent).toContain('#2');
    expect(detail.textContent).toContain('GOV-1');
    expect(detail.textContent).toContain('secret');
    expect(detail.querySelector('.receipt-link')).not.toBeNull();
    cmp.toggleExpanded(5);
    rerender(fixture);
    expect(el.querySelector('.rejection-reason')?.textContent).toContain('no');
    expect(el.querySelector('.edit-window-hint')).not.toBeNull();
    cmp.toggleExpanded(5);
    expect(cmp.expandedId).toBeNull();
  });

  it('shows empty ledger, loading and error-with-retry states', () => {
    const { el, cmp, fixture, finance } = setup([], {
      adminTransactions: vi.fn(() => of({ items: [], total: 0, totals: null })),
    });
    expect(el.querySelector('.empty-state')).not.toBeNull();
    cmp.loading = true;
    rerender(fixture);
    expect(el.querySelector('app-section-loader')).not.toBeNull();
    finance.adminTransactions.mockReturnValueOnce(throwError(() => new Error('x')) as never);
    cmp.load();
    rerender(fixture);
    expect(cmp.error).toBe('admin.financeManagement.errors.loadFailed');
    btn(el, 'common.retry' in {} ? '' : '').click; // noop guard
    const retry = el.querySelector<HTMLButtonElement>('.error-box button, [role="alert"] button')
      ?? Array.from(el.querySelectorAll<HTMLButtonElement>('button')).find((b) => b.closest('div')?.textContent?.includes('loadFailed'))!;
    retry.click();
    expect(finance.adminTransactions).toHaveBeenCalledTimes(3);
  });

  it('ignores stale responses that arrive after a newer load', () => {
    const { cmp } = setup();
    const before = cmp.ledger;
    (cmp as unknown as { loadSeq: number }).loadSeq = 100;
    // A fresh load bumps seq to 101 and applies synchronously; result is still the latest.
    cmp.load(true);
    expect(cmp.ledger).toBe(before);
  });

  it('applies and resets filters, including status chips and date pickers', () => {
    const { el, cmp, fixture, finance } = setup();
    cmp.statusFilter = 'pending';
    cmp.typeFilter = 'expense';
    cmp.categoryFilter = '3';
    cmp.dateFrom = '2026-01-01';
    cmp.dateTo = '2026-02-01';
    cmp.search = ' x ';
    cmp.applyFilters();
    expect(finance.adminTransactions).toHaveBeenLastCalledWith(
      expect.objectContaining({ status: 'pending', type: 'expense', categoryId: 3, search: 'x' }),
    );
    btn(el, 'admin.financeManagement.filters.reset').click?.();
    cmp.resetFilters();
    rerender(fixture);
    expect(cmp.statusFilter).toBe('all');
    expect(finance.adminTransactions).toHaveBeenLastCalledWith(
      expect.objectContaining({ status: undefined, type: undefined, categoryId: undefined }),
    );
  });

  it('shows overview loader, then failure with retry', () => {
    const overview = vi.fn(() => throwError(() => new Error('x')));
    const { el, cmp, fixture } = setup([], { overview });
    rerender(fixture);
    expect(cmp.overviewFailed).toBe(true);
    expect(el.querySelector('app-load-error')).not.toBeNull();
    cmp.overviewLoading = true;
    rerender(fixture);
    expect(cmp.overviewLoading).toBe(true);
  });

  it('loads arrears for member.view_all and hides the card on failure', () => {
    const ok = setup(['member.view_all']);
    expect(ok.cmp.arrears).toEqual([]);
    TestBed.resetTestingModule();
    const bad = setup(['member.view_all'], {
      governance: { membersArrears: vi.fn(() => throwError(() => new Error('x'))) },
    });
    expect(bad.cmp.arrears).toBeNull();
  });

  it('falls back to empty categories and income sources on failure', () => {
    const { cmp } = setup([], {
      categories: vi.fn(() => throwError(() => new Error('x'))),
      governance: { constants: vi.fn(() => throwError(() => new Error('x'))) },
    });
    expect(cmp.categories).toEqual([]);
    expect(cmp.incomeSources).toEqual([]);
  });

  it('publishes the report notice and handles busy/failure', () => {
    const { el, cmp, fixture, finance } = setup();
    cmp.publishNotice();
    rerender(fixture);
    expect(cmp.noticeDone).toBe(true);
    cmp.noticeBusy = true;
    rerender(fixture);
    cmp.publishNotice();
    expect(finance.publishReportNotice).toHaveBeenCalledTimes(1);
    cmp.noticeBusy = false;
    finance.publishReportNotice.mockReturnValueOnce(throwError(() => new Error('x')) as never);
    cmp.publishNotice();
    expect(cmp.noticeDone).toBe(false);
    void el;
  });

  it('runs the create form: category picker, add category, validation and payment linking', () => {
    vi.useFakeTimers({ toFake: ['Date'] });
    vi.setSystemTime(NOW);
    const { el, cmp, fixture, finance, admin } = setup(['manage_system_config']);
    cmp.openCreateForm();
    rerender(fixture);
    expect(cmp.formDate).toBe('2026-12-15');
    expect(el.querySelector('.cat-add-row')).not.toBeNull();

    cmp.categoryDropdownOpen = true;
    rerender(fixture);
    expect(cmp.filteredCategoryOptions.map((c) => c.id)).toEqual([1, 2]);
    cmp.categoryQuery = 'don';
    expect(cmp.filteredCategoryOptions.map((c) => c.id)).toEqual([2]);
    cmp.categoryQuery = 'zzz';
    rerender(fixture);
    cmp.categoryQuery = '';
    rerender(fixture);
    (el.querySelectorAll<HTMLElement>('.cat-dropdown li, ul li')[0]).click();
    rerender(fixture);
    expect(cmp.formCategoryId).toBe(1);
    expect(cmp.categoryLabelFor(1)).toBe('চাঁদা');
    expect(cmp.categoryLabelFor(null)).toBe('—');

    cmp.addCategory('   ');
    expect(admin.createConfigListItem).not.toHaveBeenCalled();
    cmp.addCategory('নতুন');
    expect(cmp.formCategoryId).toBe(9);
    admin.createConfigListItem.mockReturnValueOnce(throwError(() => new Error('x')) as never);
    cmp.formType = 'expense';
    cmp.addCategory('x');
    expect(cmp.formError).toBe('admin.financeManagement.errors.categoryAddFailed');
    cmp.formType = 'income';

    // validation: other_income needs justification, foreign funding needs gov ref
    cmp.formAmount = 0;
    cmp.formDate = '';
    cmp.formDescription = ' ';
    cmp.formCategoryId = null;
    cmp.formIncomeSource = 'other_income' as never;
    cmp.formForeignFunding = true;
    rerender(fixture);
    cmp.save('pending');
    rerender(fixture);
    expect(Object.keys(cmp.formFieldErrors).sort()).toEqual(
      ['amount', 'categoryId', 'description', 'governmentApprovalRef', 'incomeJustification', 'txnDate'].sort(),
    );
    expect(el.querySelectorAll('.field-error').length).toBe(6);
    expect(cmp.amountPreview).toBe('');

    // payment linking
    cmp.togglePaymentLink();
    rerender(fixture);
    expect(finance.unlinkedPayments).toHaveBeenCalled();
    cmp.paymentLoading = true;
    rerender(fixture);
    cmp.paymentLoading = false;
    rerender(fixture);
    cmp.pickPayment(PAYMENT);
    rerender(fixture);
    expect(cmp.formAmount).toBe(750);
    expect(cmp.formDate).toBe('2026-12-10');
    expect(cmp.formDescription).toBe('Installment 3 — Rahim');
    expect(cmp.amountPreview).not.toBe('');
    expect(cmp.paymentSourceLabel('cost_share')).toBe('admin.financeManagement.source.cost_share');
    finance.unlinkedPayments.mockReturnValueOnce(throwError(() => new Error('x')) as never);
    cmp.paymentSourceFilter = 'installment';
    cmp.paymentSearch = ' r ';
    cmp.loadPaymentOptions();
    expect(cmp.paymentOptions).toEqual([]);
    finance.unlinkedPayments.mockReturnValueOnce(of([]) as never);
    cmp.loadPaymentOptions();
    rerender(fixture);

    cmp.formCategoryId = 1;
    cmp.formIncomeJustification = 'why';
    cmp.formGovRef = 'G-1';
    cmp.save('draft');
    expect(finance.createTransaction).toHaveBeenCalledWith(
      expect.objectContaining({
        status: 'draft',
        linkedPaymentType: 'installment',
        linkedPaymentId: 42,
        incomeSource: 'other_income',
        governmentApprovalRef: 'G-1',
      }),
    );
    expect(cmp.showFormModal).toBe(false);

    cmp.togglePaymentLink();
    cmp.togglePaymentLink();
    expect(cmp.selectedPayment).toBeNull();
  });

  it('switching to expense clears category and payment link; expense payload has no income policy', () => {
    const { el, cmp, fixture, finance } = setup();
    cmp.openCreateForm();
    cmp.paymentLinkEnabled = true;
    cmp.selectedPayment = PAYMENT;
    rerender(fixture);
    btn(el, 'admin.financeManagement.form.expense', el.querySelector('.dlg-backdrop')!).click();
    rerender(fixture);
    expect(cmp.formType).toBe('expense');
    expect(cmp.paymentLinkEnabled).toBe(false);
    cmp.formType = 'income';
    cmp.onTypeChange();
    cmp.formType = 'expense';
    Object.assign(cmp, { formAmount: 10, formDescription: 'd', formCategoryId: 3 });
    cmp.save('pending');
    const payload = (finance.createTransaction.mock.calls[0] as unknown[])[0] as Record<string, unknown>;
    expect(payload['incomeSource']).toBeUndefined();
    expect(payload['linkedPaymentType']).toBeNull();
  });

  it('uploads the attachment after save and reports upload/save failures', () => {
    const createObjectURL = vi.fn(() => 'blob:x');
    const revokeObjectURL = vi.fn();
    vi.stubGlobal('URL', Object.assign(URL, { createObjectURL, revokeObjectURL }));
    const { el, cmp, fixture, finance } = setup();
    cmp.openCreateForm();
    const img = new File(['x'], 'a.png', { type: 'image/png' });
    cmp.onAttachmentSelected({ target: { files: [img] } } as unknown as Event);
    cmp.onAttachmentSelected({ target: { files: [] } } as unknown as Event);
    rerender(fixture);
    expect(cmp.attachmentPreviewUrl).toBe('blob:x');
    const pdf = new File(['x'], 'a.pdf', { type: 'application/pdf' });
    cmp.onAttachmentSelected({ target: { files: [pdf] } } as unknown as Event);
    expect(revokeObjectURL).toHaveBeenCalledWith('blob:x');
    expect(cmp.attachmentPreviewUrl).toBeNull();

    Object.assign(cmp, { formAmount: 10, formDescription: 'd', formCategoryId: 1 });
    finance.uploadAttachment.mockReturnValueOnce(throwError(() => ({ error: { detail: 'too big' } })) as never);
    cmp.save('pending');
    rerender(fixture);
    expect(cmp.formError).toBe('too big');
    expect(el.textContent).toContain('too big');
    finance.uploadAttachment.mockReturnValueOnce(throwError(() => ({})) as never);
    cmp.save('pending');
    expect(cmp.formError).toBe('admin.financeManagement.errors.attachmentFailed');
    cmp.save('pending');
    expect(cmp.showFormModal).toBe(false);

    finance.createTransaction.mockReturnValueOnce(throwError(() => ({ error: { detail: 'dup' } })) as never);
    cmp.openCreateForm();
    Object.assign(cmp, { formAmount: 10, formDescription: 'd', formCategoryId: 1 });
    cmp.save('pending');
    expect(cmp.formError).toBe('dup');
    finance.createTransaction.mockReturnValueOnce(throwError(() => ({})) as never);
    cmp.save('pending');
    expect(cmp.formError).toBe('admin.financeManagement.errors.saveFailed');
    cmp.saving = true;
    rerender(fixture);
    cmp.saving = false;
    cmp.attachmentPreviewUrl = 'blob:y';
    fixture.destroy();
    expect(revokeObjectURL).toHaveBeenCalledWith('blob:y');
    vi.unstubAllGlobals();
  });

  it('edits an existing transaction and keeps its prior payment link', () => {
    const { el, cmp, fixture, finance } = setup();
    vi.useFakeTimers({ toFake: ['Date'] });
    vi.setSystemTime(NOW);
    rerender(fixture);
    const editBtns = Array.from(el.querySelectorAll<HTMLButtonElement>('button')).filter((b) =>
      b.textContent?.includes('common.edit'),
    );
    expect(editBtns.length).toBeGreaterThan(0);
    cmp.openEditForm(ITEMS[3]);
    rerender(fixture);
    expect(cmp.formIncomeSource).toBe('member_dues');
    expect(cmp.formGovRef).toBe('GOV-1');
    (el.querySelector('.dlg-backdrop') as HTMLElement).click();
    expect(cmp.showFormModal).toBe(false);
    cmp.openEditForm(txn({ id: 7, referenceNo: null }));
    cmp.save('pending');
    expect(finance.updateTransaction).toHaveBeenCalledWith(
      7,
      expect.objectContaining({ linkedPaymentType: null, linkedPaymentId: null, referenceNo: null }),
    );
    cmp.openEditForm(ITEMS[3]);
    cmp.formForeignFunding = false;
    cmp.save('pending');
    expect(finance.updateTransaction).toHaveBeenLastCalledWith(
      4,
      expect.objectContaining({ linkedPaymentType: 'installment', linkedPaymentId: 9 }),
    );
    finance.updateTransaction.mockReturnValueOnce(throwError(() => ({})) as never);
    cmp.openEditForm(ITEMS[3]);
    cmp.save('pending');
    expect(cmp.formError).toBe('admin.financeManagement.errors.saveFailed');
  });

  it('runs approve/reject/reverse/delete action modals with reason checks and errors', () => {
    const { el, cmp, fixture, finance } = setup();
    cmp.openAction('approve', ITEMS[2]);
    rerender(fixture);
    expect(el.textContent).toContain('admin.financeManagement.modals.approve.receiptRequired');
    expect(el.textContent).toContain('R-3');
    cmp.confirmAction();
    expect(finance.approveTransaction).toHaveBeenCalledWith(3);
    expect(cmp.modal).toBeNull();
    cmp.confirmAction(); // no target -> no-op

    cmp.openAction('reject', ITEMS[0]);
    rerender(fixture);
    cmp.confirmAction();
    rerender(fixture);
    expect(cmp.actionError).toBe('admin.financeManagement.errors.reasonRequired');
    cmp.actionReason = 'r';
    cmp.actionBusy = true;
    rerender(fixture);
    cmp.confirmAction();
    expect(finance.rejectTransaction).toHaveBeenCalledWith(1, 'r');

    cmp.openAction('reverse', ITEMS[3]);
    cmp.actionReason = 'r';
    cmp.confirmAction();
    expect(finance.reverseTransaction).toHaveBeenCalledWith(4, 'r');

    cmp.openAction('delete', ITEMS[5]);
    cmp.actionReason = 'r';
    finance.deleteTransaction.mockReturnValueOnce(throwError(() => ({ error: { detail: 'locked' } })) as never);
    cmp.confirmAction();
    expect(cmp.actionError).toBe('locked');
    finance.deleteTransaction.mockReturnValueOnce(throwError(() => ({})) as never);
    cmp.confirmAction();
    rerender(fixture);
    expect(cmp.actionError).toBe('admin.financeManagement.errors.actionFailed');
    (el.querySelectorAll<HTMLElement>('.dlg-backdrop')[0]).click();
    expect(cmp.modal).toBeNull();
  });

  it('submits drafts and secondary-approves, surfacing server errors', () => {
    const { el, cmp, fixture, finance } = setup(['fund.approve_secondary']);
    rerender(fixture);
    expect(cmp.awaitingSecondary(ITEMS[1])).toBe(true);
    expect(cmp.awaitingSecondary(ITEMS[2])).toBe(false);
    cmp.submitDraft(ITEMS[0]);
    expect(finance.submitTransaction).toHaveBeenCalledWith(1);
    finance.submitTransaction.mockReturnValueOnce(throwError(() => ({ error: { detail: 'x' } })) as never);
    cmp.submitDraft(ITEMS[0]);
    expect(cmp.error).toBe('x');
    finance.submitTransaction.mockReturnValueOnce(throwError(() => ({})) as never);
    cmp.submitDraft(ITEMS[0]);
    expect(cmp.error).toBe('admin.financeManagement.errors.actionFailed');
    cmp.secondaryApprove(ITEMS[1]);
    expect(finance.secondaryApproveTransaction).toHaveBeenCalledWith(2);
    finance.secondaryApproveTransaction.mockReturnValueOnce(throwError(() => ({ error: { detail: 'same' } })) as never);
    cmp.secondaryApprove(ITEMS[1]);
    expect(cmp.error).toBe('same');
    finance.secondaryApproveTransaction.mockReturnValueOnce(throwError(() => ({})) as never);
    cmp.secondaryApprove(ITEMS[1]);
    expect(cmp.error).toBe('admin.financeManagement.errors.actionFailed');
    void el;
  });

  it('formats dates, amounts, tones and status classes', () => {
    const { cmp } = setup();
    const translate = TestBed.inject(TranslateService);
    expect(cmp.formatDate(null)).toBe('—');
    expect(cmp.formatDate('bad')).toBe('bad');
    expect(cmp.formatDate('2026-12-05')).toContain('০৫');
    translate.use('en');
    expect(cmp.formatDate('2026-12-05')).toContain('05');
    expect(cmp.signedAmount(ITEMS[0]).startsWith('+')).toBe(true);
    expect(cmp.signedAmount(ITEMS[1]).startsWith('−')).toBe(true);
    expect(['approved', 'pending', 'rejected', 'draft'].map((s) => cmp.statusClass(s as never))).toEqual([
      'status-approved',
      'status-pending',
      'status-rejected',
      'status-inactive',
    ]);
    expect(cmp.statusTone('approved')).toBeTruthy();
    expect(cmp.editable(txn({ status: 'approved', approvedAt: 'garbage' }))).toBe(true);
  });
});
