import { ComponentFixture, TestBed } from '@angular/core/testing';
import { ActivatedRoute, convertToParamMap } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, of, throwError, type Observable } from 'rxjs';
import { afterEach, describe, expect, it, vi } from 'vitest';
import {
  AdminService,
  type AdminFeeType,
  type AdminFeeTypeVersion,
} from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { FeeSettingsComponent } from './fee-settings.component';

function feeType(patch: Partial<AdminFeeType>): AdminFeeType {
  return {
    key: 'admission_fee',
    labelBn: 'ভর্তি ফি',
    labelEn: 'Admission Fee',
    calculationType: 'fixed',
    unit: 'taka',
    isRecurring: false,
    isPayOnce: true,
    feeCategory: 'other',
    isActive: true,
    sortOrder: 0,
    createdAt: '2000-01-01',
    currentVersion: { values: { admission_fee: 500 }, unit: 'taka', startDate: '2000-01-01' },
    paymentCount: 0,
    ...patch,
  };
}

const FIXED = feeType({ key: 'gate_fee', labelEn: 'Gate Fee', labelBn: 'গেট ফি' });
const TIERED = feeType({
  key: 'monthly_subscription',
  calculationType: 'tiered',
  feeCategory: 'installment',
  currentVersion: {
    values: {
      monthly_subscription_base_amount: 100,
      monthly_subscription_additional_rate: 10,
      monthly_subscription_base_threshold: 5,
    },
    unit: 'taka',
    startDate: '2001-01-01',
  },
});
const HEAD = feeType({
  key: 'picnic_fee',
  calculationType: 'head_additional',
  currentVersion: {
    values: { picnic_fee_additional_head: 200, picnic_fee: 500 },
    unit: 'taka',
    startDate: '2002-01-01',
  },
});
const VARIABLE = feeType({
  key: 'donation',
  calculationType: 'variable',
  currentVersion: {
    values: { donation_min: 10, donation_max: 1000 },
    unit: 'taka',
    startDate: '2003-01-01',
  },
  paymentCount: 3,
});
const INACTIVE = feeType({ key: 'old_fee', isActive: false, currentVersion: null });
const ALL = [FIXED, TIERED, HEAD, VARIABLE, INACTIVE];

const HISTORY: AdminFeeTypeVersion[] = [
  {
    startDate: '2001-01-01',
    endDate: null,
    status: 1,
    unit: 'taka',
    values: { monthly_subscription_base_amount: 100, monthly_subscription_min: 1 },
  } as unknown as AdminFeeTypeVersion,
  {
    startDate: '2000-01-01',
    endDate: '2000-12-31',
    status: 0,
    unit: 'taka',
    values: { x: 5 },
  } as unknown as AdminFeeTypeVersion,
];

interface SetupOptions {
  feeTypes$?: Observable<AdminFeeType[]>;
  canManage?: boolean;
  wizardOn?: boolean;
  queryKey?: string;
  api?: Partial<Record<string, ReturnType<typeof vi.fn>>>;
}

function setup(options: SetupOptions = {}) {
  const api = {
    getFeeTypes: vi.fn(() => options.feeTypes$ ?? of(ALL)),
    getFeeTypeVersions: vi.fn(() => of(HISTORY)),
    createFeeTypeVersion: vi.fn(() => of({})),
    createFeeType: vi.fn(() => of({})),
    updateFeeType: vi.fn(() => of({})),
    calculateFeeType: vi.fn(() => of({ total: 1234.5 })),
    ...options.api,
  };
  TestBed.configureTestingModule({
    imports: [FeeSettingsComponent],
    providers: [
      provideTranslateService(),
      { provide: AdminService, useValue: api },
      { provide: AuthService, useValue: { hasPermission: () => options.canManage ?? true } },
      {
        provide: ActivatedRoute,
        useValue: {
          snapshot: {
            queryParamMap: convertToParamMap(options.queryKey ? { key: options.queryKey } : {}),
          },
        },
      },
      { provide: FeatureFlagService, useValue: { isEnabled: () => options.wizardOn ?? false } },
    ],
  });
  const fixture = TestBed.createComponent(FeeSettingsComponent);
  fixture.detectChanges();
  const component = fixture.componentInstance;
  const el = fixture.nativeElement as HTMLElement;
  const render = () => {
    (component as unknown as { cdr: { markForCheck(): void } }).cdr.markForCheck();
    fixture.detectChanges();
  };
  return { fixture, component, el, api, render };
}

function text(f: ComponentFixture<unknown>): string {
  return (f.nativeElement as HTMLElement).textContent ?? '';
}

afterEach(() => {
  vi.useRealTimers();
});

describe('FeeSettingsComponent rendering states', () => {
  it('shows loaders while fee types are loading', () => {
    const { el } = setup({ feeTypes$: NEVER });
    expect(el.querySelectorAll('app-section-loader').length).toBeGreaterThanOrEqual(3);
    expect(el.querySelector('.kpi-grid')).toBeNull();
  });

  it('shows the empty state with a create button for managers', () => {
    const { el, component } = setup({ feeTypes$: of([]) });
    expect(text({ nativeElement: el } as ComponentFixture<unknown>)).toContain(
      'admin.feeSettings.noSettings',
    );
    const btn = el.querySelector('.empty-state-block button') as HTMLButtonElement;
    btn.click();
    expect(component.dialogOpen).toBe(true);
  });

  it('hides manager-only controls for read-only users', () => {
    const { el } = setup({ feeTypes$: of([]), canManage: false });
    expect(el.querySelector('.empty-state-block button')).toBeNull();
  });

  it('shows the load error banner when fee types fail', () => {
    const { component, el } = setup({ feeTypes$: throwError(() => new Error('x')) });
    expect(component.error).toBe('admin.feeSettings.errors.loadFailed');
    expect(el.querySelector('.error-box')).not.toBeNull();
  });

  it('renders grouped rows with badges, summaries and status switches', () => {
    const { el, component } = setup();
    expect(el.querySelectorAll('.fee-group-header').length).toBe(2);
    expect(el.querySelector('.no-version-badge')).not.toBeNull();
    expect(el.querySelector('.inactive-badge')).not.toBeNull();
    expect(el.querySelectorAll('.fee-switch').length).toBe(ALL.length);
    expect(component.calcFeeKey).toBe('monthly_subscription');
  });

  it('renders read-only status pills when the user cannot manage fees', () => {
    const { el } = setup({ canManage: false });
    expect(el.querySelector('.fee-switch')).toBeNull();
    expect(el.querySelector('.status-active')).not.toBeNull();
    expect(el.querySelector('.status-inactive')).not.toBeNull();
  });

  it('renders the wizard and tucks classic tools under advanced options when enabled', () => {
    const { el } = setup({ wizardOn: true });
    expect(el.querySelector('app-fee-rate-wizard')).not.toBeNull();
    expect(el.querySelector('[data-testid="fee-advanced"]')).not.toBeNull();
  });

  it('filters rows by the search term', () => {
    const { component, render, el } = setup();
    component.search = 'donation';
    render();
    expect(component.filteredGroups).toHaveLength(1);
    expect(el.querySelectorAll('.fee-group-header').length).toBe(1);
  });

  it('preselects the fee key from the query string', () => {
    const { component } = setup({ queryKey: 'gate_fee' });
    expect(component.draftKey).toBe('gate_fee');
  });

  it('falls back to the first fee with a version for the calculator', () => {
    const { component } = setup({ feeTypes$: of([INACTIVE, FIXED]) });
    expect(component.calcFeeKey).toBe('gate_fee');
  });
});

describe('FeeSettingsComponent add-version form', () => {
  const cases: [AdminFeeType, string[]][] = [
    [TIERED, ['#draftBaseAmount', '#draftAdditionalRate', '#draftBaseThreshold']],
    [HEAD, ['#draftHeadFee', '#draftAdditionalHeadFee']],
    [VARIABLE, ['#draftMinAmount', '#draftMaxAmount']],
    [FIXED, ['#draftValue']],
  ];

  it.each(cases)('renders the inputs for %s', (ft, ids) => {
    const { component, render, el } = setup();
    component.draftKey = ft.key;
    component.onDraftKeyChange();
    render();
    for (const id of ids) expect(el.querySelector(id)).not.toBeNull();
    expect(el.querySelector('#draftUnit')).not.toBeNull();
    expect(el.querySelector('.form-actions')).not.toBeNull();
    expect(component.draftUnit).toBe('taka');
  });

  it('validates each calculation type before allowing save', () => {
    const { component } = setup();
    component.draftKey = TIERED.key;
    expect(component.canSaveVersion).toBe(false);
    component.draftBaseAmount = 1;
    component.draftAdditionalRate = 1;
    component.draftBaseThreshold = 1;
    expect(component.canSaveVersion).toBe(true);

    component.draftKey = HEAD.key;
    component.draftHeadFee = 1;
    component.draftAdditionalHeadFee = 0;
    expect(component.canSaveVersion).toBe(true);

    component.draftKey = VARIABLE.key;
    expect(component.canSaveVersion).toBe(false);
    component.draftMaxAmount = 5;
    expect(component.canSaveVersion).toBe(true);

    component.draftKey = FIXED.key;
    component.draftValue = 10;
    expect(component.canSaveVersion).toBe(true);

    component.draftKey = 'missing';
    expect(component.canSaveVersion).toBe(false);
  });

  it('does not open the confirm modal when the form is invalid', () => {
    const { component } = setup();
    component.openVersionConfirm();
    expect(component.confirmVersionOpen).toBe(false);
  });

  it.each([
    [
      TIERED,
      { draftBaseAmount: 1, draftAdditionalRate: 2, draftBaseThreshold: 3 },
      { baseAmount: 1, additionalRate: 2, baseThreshold: 3 },
    ],
    [HEAD, { draftHeadFee: 4, draftAdditionalHeadFee: 5 }, { headFee: 4, additionalHeadFee: 5 }],
    [VARIABLE, { draftMinAmount: 6, draftMaxAmount: 7 }, { minAmount: 6, maxAmount: 7 }],
    [FIXED, { draftValue: 8 }, { value: 8 }],
  ] as const)('saves a %s version with the right payload', (ft, draft, expected) => {
    vi.useFakeTimers();
    const { component, api } = setup();
    component.draftKey = ft.key;
    Object.assign(component, draft);
    component.draftStartDate = '2030-01-01';
    component.openVersionConfirm();
    expect(component.confirmVersionOpen).toBe(true);
    component.saveVersion();
    expect(api.createFeeTypeVersion).toHaveBeenCalledWith(
      ft.key,
      expect.objectContaining({ ...expected, startDate: '2030-01-01' }),
    );
    expect(component.draftKey).toBe('');
    expect(component.successMessage).toBe('admin.feeSettings.versionSaved');
    vi.advanceTimersByTime(4000);
    expect(component.successMessage).toBe('');
  });

  it('shows the server detail when saving a version fails', () => {
    const { component, render, el } = setup({
      api: {
        createFeeTypeVersion: vi.fn(() => throwError(() => ({ error: { detail: 'overlap' } }))),
      },
    });
    component.draftKey = FIXED.key;
    component.draftValue = 1;
    component.saveVersion();
    render();
    expect(component.saveError).toBe('overlap');
    expect(el.textContent).toContain('overlap');
  });

  it('falls back to a generic message when saving a version fails without detail', () => {
    const { component } = setup({
      api: { createFeeTypeVersion: vi.fn(() => throwError(() => new Error('x'))) },
    });
    component.draftKey = FIXED.key;
    component.draftValue = 1;
    component.saveVersion();
    expect(component.saveError).toBe('admin.feeSettings.errors.saveFailed');
  });

  it('ignores save when nothing is selected', () => {
    const { component, api } = setup();
    component.saveVersion();
    expect(api.createFeeTypeVersion).not.toHaveBeenCalled();
  });
});

describe('FeeSettingsComponent history', () => {
  it('expands, renders and collapses the version history', () => {
    const { component, render, el, api } = setup();
    component.toggleHistory(TIERED);
    render();
    expect(api.getFeeTypeVersions).toHaveBeenCalledWith(TIERED.key);
    expect(el.querySelector('.history-table')).not.toBeNull();
    expect(el.querySelectorAll('.history-table tbody tr').length).toBe(2);
    component.toggleHistory(TIERED);
    expect(component.expandedKey).toBeNull();
    expect(component.history).toEqual([]);
  });

  it('shows a loader while history is loading', () => {
    const { component, render, el } = setup({ api: { getFeeTypeVersions: vi.fn(() => NEVER) } });
    component.toggleHistory(FIXED);
    render();
    expect(component.loadingHistory).toBe(true);
    expect(el.querySelector('td[colspan="7"] app-section-loader')).not.toBeNull();
  });

  it('reports an error when history fails', () => {
    const { component } = setup({
      api: { getFeeTypeVersions: vi.fn(() => throwError(() => new Error('x'))) },
    });
    component.toggleHistory(FIXED);
    expect(component.error).toBe('admin.feeSettings.errors.loadHistoryFailed');
    expect(component.loadingHistory).toBe(false);
  });

  it('labels version values by their key suffix', () => {
    const { component } = setup();
    expect(component.versionValueLabel('x_base_amount')).toBe('admin.feeSettings.form.baseAmount');
    expect(component.versionValueLabel('x_max')).toBe('admin.feeSettings.calc.max');
    expect(component.versionValueLabel('x')).toBe('admin.feeSettings.form.headFee');
  });
});

describe('FeeSettingsComponent fee type dialog', () => {
  it('creates a fee type with an auto-slugged key', () => {
    vi.useFakeTimers();
    const { component, render, el, api } = setup();
    (el.querySelector('app-page-header button') as HTMLButtonElement).click();
    render();
    expect(el.querySelector('[role="dialog"]')).not.toBeNull();
    component.draft.labelBn = 'নতুন';
    component.draft.labelEn = '  New Gate Fee! ';
    component.onLabelEnChange();
    expect(component.draft.key).toBe('new_gate_fee');
    expect(component.dialogChanged).toBe(true);
    component.submitFeeType();
    expect(api.createFeeType).toHaveBeenCalledWith(
      expect.objectContaining({ key: 'new_gate_fee' }),
    );
    expect(component.dialogOpen).toBe(false);
    expect(component.draftKey).toBe('new_gate_fee');
    expect(component.successMessage).toBe('admin.feeSettings.feeTypeCreated');
  });

  it('stops auto-slugging once the key was edited by hand', () => {
    const { component } = setup();
    component.openNewFeeDialog();
    component.draft.key = 'custom';
    component.onKeyInput();
    component.draft.labelEn = 'Other';
    component.onLabelEnChange();
    expect(component.draft.key).toBe('custom');
  });

  it('flags invalid and taken keys', () => {
    const { component, render, el } = setup();
    component.openNewFeeDialog();
    expect(component.keyError).toBe('');
    component.draft.key = '9bad';
    render();
    expect(component.keyError).toBe('admin.feeSettings.newFee.keyInvalid');
    expect(el.querySelector('.field-error')).not.toBeNull();
    component.draft.key = 'gate_fee';
    expect(component.keyError).toBe('admin.feeSettings.newFee.keyTaken');
    expect(component.canSubmitFeeType).toBe(false);
    component.submitFeeType();
  });

  it('shows create errors with server detail or a fallback', () => {
    const createFeeType = vi
      .fn()
      .mockReturnValueOnce(throwError(() => ({ error: { detail: 'dup' } })))
      .mockReturnValueOnce(throwError(() => new Error('x')));
    const { component, render, el } = setup({ api: { createFeeType } });
    component.openNewFeeDialog();
    Object.assign(component.draft, { labelBn: 'a', labelEn: 'b', key: 'brand_new' });
    component.submitFeeType();
    render();
    expect(component.feeTypeError).toBe('dup');
    expect(el.querySelector('.dlg-error')).not.toBeNull();
    component.submitFeeType();
    expect(component.feeTypeError).toBe('admin.feeSettings.errors.saveFailed');
  });

  it('edits only the changed fields of an existing fee type', () => {
    const { component, render, el, api } = setup();
    const editButtons = Array.from(el.querySelectorAll('button')).filter((b) =>
      b.textContent?.includes('admin.feeSettings.table.edit'),
    );
    editButtons[0].click();
    render();
    expect(component.dialogMode).toBe('edit');
    expect(component.dialogChanged).toBe(false);
    component.draft.labelEn = 'Renamed';
    component.submitFeeType();
    expect(api.updateFeeType).toHaveBeenCalledWith(component.editingKey, { labelEn: 'Renamed' });
    expect(component.successMessage).toBe('admin.feeSettings.feeTypeUpdated');
  });

  it('shows update errors with server detail or a fallback', () => {
    const updateFeeType = vi
      .fn()
      .mockReturnValueOnce(throwError(() => ({ error: { detail: 'nope' } })))
      .mockReturnValueOnce(throwError(() => new Error('x')));
    const { component } = setup({ api: { updateFeeType } });
    component.openEditFeeDialog(FIXED);
    component.draft.unit = 'percent';
    component.submitFeeType();
    expect(component.feeTypeError).toBe('nope');
    component.submitFeeType();
    expect(component.feeTypeError).toBe('admin.feeSettings.errors.saveFailed');
  });

  it('closes on backdrop click', () => {
    const { component, render, el } = setup();
    component.openNewFeeDialog();
    render();
    (el.querySelector('.fee-dialog-backdrop') as HTMLElement).click();
    expect(component.dialogOpen).toBe(false);
  });
});

describe('FeeSettingsComponent active toggle', () => {
  it('asks for confirmation before deactivating a fee with payments', () => {
    const { component, api } = setup();
    component.requestToggleActive(VARIABLE);
    expect(component.confirmDeactivateOpen).toBe(true);
    expect(api.updateFeeType).not.toHaveBeenCalled();
    component.confirmDeactivate();
    expect(api.updateFeeType).toHaveBeenCalledWith('donation', { isActive: false });
    expect(component.successMessage).toBe('admin.feeSettings.feeDeactivated');
    expect(component.pendingToggle).toBeNull();
  });

  it('cancels a pending deactivation', () => {
    const { component, api } = setup();
    component.requestToggleActive(VARIABLE);
    component.cancelDeactivate();
    expect(component.confirmDeactivateOpen).toBe(false);
    expect(api.updateFeeType).not.toHaveBeenCalled();
  });

  it('activates an inactive fee straight away', () => {
    const { component, api } = setup();
    component.requestToggleActive(INACTIVE);
    expect(api.updateFeeType).toHaveBeenCalledWith('old_fee', { isActive: true });
    expect(component.successMessage).toBe('admin.feeSettings.feeActivated');
  });

  it('reports toggle failures and ignores read-only users', () => {
    const failing = setup({
      api: { updateFeeType: vi.fn(() => throwError(() => new Error('x'))) },
    });
    failing.component.requestToggleActive(FIXED);
    expect(failing.component.error).toBe('admin.feeSettings.errors.saveFailed');
    TestBed.resetTestingModule();
    const readOnly = setup({ canManage: false });
    readOnly.component.requestToggleActive(FIXED);
    expect(readOnly.api.updateFeeType).not.toHaveBeenCalled();
  });
});

describe('FeeSettingsComponent calculator', () => {
  it.each([
    [TIERED, '#calcLandSize', { landSize: 2 }],
    [HEAD, '#calcHeads', { additionalHeads: 0 }],
    [VARIABLE, '#calcAmount', { amount: 50 }],
  ] as const)('renders inputs and calculates for %s', (ft, id, payload) => {
    const { component, render, el, api } = setup();
    component.calcFeeKey = ft.key;
    component.onCalcFeeChange();
    component.calcLandSize = 2;
    component.calcAmount = 50;
    render();
    expect(el.querySelector(id)).not.toBeNull();
    (el.querySelector('.calc-actions button') as HTMLButtonElement).click();
    render();
    expect(api.calculateFeeType).toHaveBeenCalledWith(ft.key, payload);
    expect(el.textContent).toContain('৳ 1,234.5');
  });

  it('shows the fixed summary instead of a calculate button', () => {
    const { component, render, el } = setup();
    component.calcFeeKey = FIXED.key;
    render();
    expect(el.querySelector('.calc-actions')).toBeNull();
    expect(el.textContent).toContain('admin.feeSettings.fixedSummary');
  });

  it('shows a spinner while calculating', () => {
    const { component, render, el } = setup({ api: { calculateFeeType: vi.fn(() => NEVER) } });
    component.calculate();
    render();
    expect(el.querySelector('.spinner')).not.toBeNull();
  });

  it('shows string, object and fallback calculation errors', () => {
    const calculateFeeType = vi
      .fn()
      .mockReturnValueOnce(throwError(() => ({ error: { detail: 'bad size' } })))
      .mockReturnValueOnce(throwError(() => ({ error: { detail: { message: 'obj msg' } } })))
      .mockReturnValueOnce(throwError(() => new Error('x')));
    const { component, render, el } = setup({ api: { calculateFeeType } });
    component.calculate();
    render();
    expect(component.calcError).toBe('bad size');
    expect(el.textContent).toContain('bad size');
    component.calculate();
    expect(component.calcError).toBe('obj msg');
    component.calculate();
    expect(component.calcError).toBe('admin.feeSettings.calc.unavailable');
  });

  it('does nothing without a selected calculator fee', () => {
    const { component, api } = setup();
    component.calcFeeKey = 'missing';
    component.calculate();
    expect(api.calculateFeeType).not.toHaveBeenCalled();
  });
});

describe('FeeSettingsComponent display helpers', () => {
  it('summarises every calculation type', () => {
    const { component } = setup();
    expect(component.summary(FIXED)).toBe('admin.feeSettings.fixedSummary');
    expect(component.summary(TIERED)).toBe('admin.feeSettings.tieredSummary');
    expect(component.summary(HEAD)).toBe('admin.feeSettings.headSummary');
    expect(component.summary(INACTIVE)).toBe('—');
    expect(component.summary(VARIABLE)).toBe('admin.feeSettings.variableRange');
    const variable = (values: Record<string, number> | null) =>
      feeType({
        key: 'v',
        calculationType: 'variable',
        currentVersion: values ? { values, unit: 'taka', startDate: 'x' } : null,
      });
    expect(component.summary(variable(null))).toBe('admin.feeSettings.calcTypes.variable');
    expect(component.summary(variable({ v_min: 1 }))).toBe('admin.feeSettings.variableMin');
    expect(component.summary(variable({ v_max: 1 }))).toBe('admin.feeSettings.variableMax');
    expect(component.summary(variable({}))).toBe('admin.feeSettings.calcTypes.variable');
  });

  it('labels fees in the current language', () => {
    const { component } = setup();
    expect(component.feeLabel(FIXED)).toBe('গেট ফি');
    expect(component.feeLabel(TIERED)).toBe(TIERED.labelBn);
  });

  it('formats taka and dashes for empty values', () => {
    const { component } = setup();
    expect(component.formatTaka(null)).toBe('—');
    expect(component.formatTaka(undefined)).toBe('—');
    expect(component.formatTaka(1500)).toBe('৳ 1,500');
  });
});
