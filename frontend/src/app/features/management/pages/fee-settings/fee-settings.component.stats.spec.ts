import { TestBed } from '@angular/core/testing';
import { ActivatedRoute, convertToParamMap } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { of } from 'rxjs';
import { describe, expect, it } from 'vitest';
import { AdminService, type AdminFeeType } from '../../../../core/services/admin.service';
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

function setup(feeTypes: AdminFeeType[]): FeeSettingsComponent {
  TestBed.configureTestingModule({
    imports: [FeeSettingsComponent],
    providers: [
      provideTranslateService(),
      {
        provide: AdminService,
        useValue: {
          getFeeTypes: () => of(feeTypes),
          getFeeSettingHistory: () => of([]),
          createFeeSettingVersion: () => of({}),
        },
      },
      { provide: AuthService, useValue: { hasPermission: () => true } },
      { provide: ActivatedRoute, useValue: { snapshot: { queryParamMap: convertToParamMap({}) } } },
      { provide: FeatureFlagService, useValue: { isEnabled: () => false } },
    ],
  });
  const fixture = TestBed.createComponent(FeeSettingsComponent);
  fixture.detectChanges();
  return fixture.componentInstance;
}

describe('FeeSettingsComponent summary counts', () => {
  it('counts inactive fee types', () => {
    const component = setup([
      feeType({ key: 'a' }),
      feeType({ key: 'b', isActive: false }),
      feeType({ key: 'c', isActive: false }),
    ]);
    expect(component.inactiveFeeCount).toBe(2);
  });

  it('counts fixed fee types without a current version as missing a version', () => {
    const component = setup([feeType({ key: 'a' }), feeType({ key: 'b', currentVersion: null })]);
    expect(component.missingVersionCount).toBe(1);
  });

  it('never counts variable fee types as missing a version', () => {
    const component = setup([
      feeType({ key: 'v', calculationType: 'variable', currentVersion: null }),
    ]);
    expect(component.missingVersionCount).toBe(0);
  });

  it('reports zero for both counts when there are no fee types', () => {
    const component = setup([]);
    expect([component.inactiveFeeCount, component.missingVersionCount]).toEqual([0, 0]);
  });
});
