import { TestBed } from '@angular/core/testing';
import { ActivatedRoute, convertToParamMap } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { of } from 'rxjs';
import { describe, expect, it } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import { FeesManagementComponent } from './fees-management.component';

function setup(totalCollected: number): FeesManagementComponent {
  TestBed.configureTestingModule({
    imports: [FeesManagementComponent],
    providers: [
      provideTranslateService(),
      {
        provide: AdminService,
        useValue: {
          getFeeTypes: () => of([]),
          getFeePayments: () => of({ items: [], totalCollected, count: 0 }),
        },
      },
      { provide: ActivatedRoute, useValue: { snapshot: { queryParamMap: convertToParamMap({}) } } },
    ],
  });
  const fixture = TestBed.createComponent(FeesManagementComponent);
  fixture.detectChanges();
  return fixture.componentInstance;
}

describe('FeesManagementComponent totalCollectedLabel', () => {
  it('formats the collected total as taka with two decimals and grouping', () => {
    expect(setup(1234.5).totalCollectedLabel).toBe('৳ 1,234.50');
  });

  it('shows zero as ৳ 0.00 when nothing was collected', () => {
    expect(setup(0).totalCollectedLabel).toBe('৳ 0.00');
  });
});
