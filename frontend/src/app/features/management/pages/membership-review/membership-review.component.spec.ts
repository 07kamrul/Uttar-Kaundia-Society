import { TestBed, ComponentFixture } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { vi } from 'vitest';
import {
  GovernanceService,
  type MembershipApplication,
  type SlaInfo,
} from '../../../../core/services/governance.service';
import { AdminService } from '../../../../core/services/admin.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { MembershipReviewComponent } from './membership-review.component';

function sla(state: SlaInfo['state'], days = 3): SlaInfo {
  return { state, days_remaining: days } as SlaInfo;
}

const APP: MembershipApplication = {
  id: 1,
  application_no: 'APP-0001',
  full_name: 'জন ডো',
  father_name: 'বাবা',
  mother_name: 'মা',
  mobile: '01712345678',
  email: 'j@example.com',
  ownership_type: 'single',
  has_nid_document: true,
  has_ownership_document: true,
  consent: true,
  status: 'received',
  submitted_at: '2026-01-01',
  sla_due_at: '2026-01-15',
  sla: sla('met'),
  timeline: [{ event: 'submitted', at: '2026-01-01', actor: null }],
} as unknown as MembershipApplication;

describe('MembershipReviewComponent', () => {
  function setup(
    options: {
      rows?: MembershipApplication[];
      listError?: boolean;
      consoleOn?: boolean;
    } = {},
  ) {
    const listApplications = vi.fn(() =>
      options.listError ? throwError(() => new Error('down')) : of(options.rows ?? [APP]),
    );
    const governance = {
      startReview: vi.fn(() => of({ ...APP, status: 'under_review' })),
      approveApplication: vi.fn(() => of({ ...APP, status: 'approved' })),
      rejectApplication: vi.fn(() => of({ ...APP, status: 'rejected' })),
      applicationLetter: vi.fn(() => of(new Blob(['pdf']))),
    };
    TestBed.configureTestingModule({
      imports: [MembershipReviewComponent],
      providers: [
        provideTranslateService(),
        { provide: AdminService, useValue: { listApplications } },
        { provide: GovernanceService, useValue: governance },
        {
          provide: FeatureFlagService,
          useValue: {
            isEnabled: (key: string) => options.consoleOn === true && key === 'admin_console',
          },
        },
      ],
    });
    const fixture = TestBed.createComponent(MembershipReviewComponent);
    fixture.detectChanges();
    return { fixture, component: fixture.componentInstance, listApplications, governance };
  }

  const buttons = (f: ComponentFixture<unknown>, text: string) =>
    Array.from(f.nativeElement.querySelectorAll('button') as NodeListOf<HTMLButtonElement>).filter(
      (b) => b.textContent!.includes(text),
    );

  it('loads applications and renders them with a status pill and sla badge', () => {
    const { fixture } = setup();
    expect(fixture.componentInstance.applications()).toHaveLength(1);
    expect(fixture.componentInstance.loading()).toBe(false);
    expect(fixture.nativeElement.querySelector('app-status-pill')).not.toBeNull();
    expect(fixture.nativeElement.querySelector('.ds-badge')).not.toBeNull();
  });

  it('shows the empty state when there are no applications', () => {
    const { fixture } = setup({ rows: [] });
    expect(fixture.componentInstance.applications()).toHaveLength(0);
    expect(fixture.componentInstance.loading()).toBe(false);
  });

  it('clears the loading flag when loading fails', () => {
    const { fixture } = setup({ listError: true });
    expect(fixture.componentInstance.loading()).toBe(false);
    expect(fixture.componentInstance.applications()).toHaveLength(0);
  });

  it('passes the active filter (and search term) to listApplications', () => {
    const { component, listApplications } = setup();
    listApplications.mockClear();
    component.filter.set('received');
    component.load();
    expect(listApplications).toHaveBeenLastCalledWith('received', undefined);

    component.onSearch('john');
    expect(listApplications).toHaveBeenLastCalledWith('received', 'john');

    component.filter.set('all');
    component.onSearch('');
    expect(listApplications).toHaveBeenLastCalledWith(undefined, undefined);
  });

  it('reloads when a filter chip is clicked', () => {
    const { fixture, listApplications } = setup();
    listApplications.mockClear();
    const chip = buttons(fixture, 'received').find((b) => b.classList.contains('mr-chip'));
    chip!.click();
    expect(listApplications).toHaveBeenCalledTimes(1);
  });

  it('toggles the detail row open and closed', () => {
    const { fixture, component } = setup();
    expect(fixture.nativeElement.querySelector('.detail-row')).toBeNull();
    buttons(fixture, 'membershipReview.details')[0].click();
    fixture.detectChanges();
    expect(component.openId()).toBe(1);
    expect(fixture.nativeElement.querySelector('.detail-row')).not.toBeNull();
    // opening resets any pending reject form
    component.rejectingId.set(1);
    buttons(fixture, 'membershipReview.details')[0].click();
    fixture.detectChanges();
    expect(component.openId()).toBeNull();
    expect(component.rejectingId()).toBeNull();
  });

  it('startReview calls the API and reloads the list', () => {
    const { component, governance, listApplications } = setup();
    listApplications.mockClear();
    component.startReview({ ...APP });
    expect(governance.startReview).toHaveBeenCalledWith(1);
    expect(listApplications).toHaveBeenCalledTimes(1);
  });

  it('approve calls the API with the general member class and reloads', () => {
    const { component, governance, listApplications } = setup();
    listApplications.mockClear();
    component.approve({ ...APP, status: 'under_review' });
    expect(governance.approveApplication).toHaveBeenCalledWith(1, 'general');
    expect(listApplications).toHaveBeenCalledTimes(1);
  });

  it('reject ignores an empty reason and submits a non-empty one', () => {
    const { component, governance } = setup();
    component.rejectReason = '   ';
    component.reject({ ...APP });
    expect(governance.rejectApplication).not.toHaveBeenCalled();

    component.rejectingId.set(1);
    component.rejectReason = 'নথি অসম্পূর্ণ';
    component.reject({ ...APP });
    expect(governance.rejectApplication).toHaveBeenCalledWith(1, 'নথি অসম্পূর্ণ');
    expect(component.rejectReason).toBe('');
    expect(component.rejectingId()).toBeNull();
  });

  it('downloads the letter as a pdf blob', () => {
    const createObjectURL = vi.fn(() => 'blob:letter');
    const revokeObjectURL = vi.fn();
    vi.stubGlobal('URL', { ...URL, createObjectURL, revokeObjectURL });
    vi.useFakeTimers();
    try {
      const { component, governance } = setup();
      component.downloadLetter({ ...APP });
      expect(governance.applicationLetter).toHaveBeenCalledWith(1);
      expect(createObjectURL).toHaveBeenCalled();
      vi.advanceTimersByTime(1000);
      expect(revokeObjectURL).toHaveBeenCalledWith('blob:letter');
    } finally {
      vi.useRealTimers();
      vi.unstubAllGlobals();
    }
  });

  it('shows the reject form inside the detail row', () => {
    const { fixture } = setup({ consoleOn: false });
    buttons(fixture, 'membershipReview.details')[0].click();
    fixture.detectChanges();
    buttons(fixture, 'membershipReview.reject')[0].click();
    fixture.detectChanges();
    expect(fixture.componentInstance.rejectingId()).toBe(1);
    expect(fixture.nativeElement.querySelector('textarea')).not.toBeNull();
    expect(fixture.componentInstance.reasonCategory).toBeDefined();
  });

  it('marks overdue received rows', () => {
    const { fixture } = setup({
      rows: [{ ...APP, sla: sla('overdue', -2) }],
    });
    expect(fixture.nativeElement.querySelector('tr.overdue')).not.toBeNull();
  });

  it('does not mark approved rows as overdue even when the sla lapsed', () => {
    const { fixture } = setup({
      rows: [{ ...APP, status: 'approved', sla: sla('overdue', -2) }],
    });
    expect(fixture.nativeElement.querySelector('tr.overdue')).toBeNull();
  });

  it('maps statuses to legacy tones across all branches', () => {
    const { component } = setup();
    expect(component.statusTone('approved')).toBe('good');
    expect(component.statusTone('rejected')).toBe('bad');
    expect(component.statusTone('under_review')).toBe('warn');
    expect(component.statusTone('received')).toBe('neutral');
  });

  it('maps legacy tones onto the stitch v3 pill tones', () => {
    const { component } = setup();
    expect(component.pillTone('approved')).toBe('success');
    expect(component.pillTone('rejected')).toBe('error');
    expect(component.pillTone('under_review')).toBe('warning');
    expect(component.pillTone('received')).toBe('neutral');
  });

  it('maps sla states to badge tones across all branches', () => {
    const { component } = setup();
    expect(component.slaTone(sla('met'))).toBe('good');
    expect(component.slaTone(sla('overdue'))).toBe('bad');
    expect(component.slaTone(sla('due_soon'))).toBe('warn');
    expect(component.slaTone(sla('on_track'))).toBe('neutral');
  });
});
