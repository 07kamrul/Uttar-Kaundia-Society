import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { vi } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import type { Member, SubmissionStatus } from '../../../../core/models/admin.model';
import { MembersListComponent } from './members-list.component';

function member(i: number, status: SubmissionStatus = 'approved', dueInstallments = 0): Member {
  return {
    id: String(i),
    memberId: `KAM-2026-${String(i).padStart(4, '0')}`,
    status,
    fullName: `Member ${i}`,
    mobile: `0171100${String(i).padStart(4, '0')}`,
    dueInstallments,
  };
}

describe('MembersListComponent (সদস্য তালিকা)', () => {
  function setup(rows: Member[], listMembers = vi.fn(() => of(rows))) {
    TestBed.configureTestingModule({
      imports: [MembersListComponent],
      providers: [
        provideRouter([]),
        provideTranslateService(),
        {
          provide: AdminService,
          useValue: { listMembers, getMemberProfile: vi.fn(() => of(null)) },
        },
        { provide: AuthService, useValue: { hasPermission: () => false } },
        { provide: FeatureFlagService, useValue: { isEnabled: () => false } },
      ],
    });
    const fixture = TestBed.createComponent(MembersListComponent);
    fixture.detectChanges();
    return { fixture, cmp: fixture.componentInstance, el: fixture.nativeElement as HTMLElement };
  }

  it('shows the total member count in the header', () => {
    const { el } = setup([member(1), member(2), member(3)]);
    expect(el.querySelector('[data-testid="members-total"]')?.textContent).toContain(
      'admin.membersList.total',
    );
    expect(el.querySelectorAll('tbody tr[data-member-row]').length).toBe(3);
  });

  it('filters rows by status chip', () => {
    const { fixture, cmp, el } = setup([
      member(1, 'approved'),
      member(2, 'pending'),
      member(3, 'rejected'),
    ]);
    cmp.setStatus('pending');
    fixture.detectChanges();
    const rows = el.querySelectorAll('tbody tr[data-member-row]');
    expect(rows.length).toBe(1);
    expect(rows[0].textContent).toContain('Member 2');
    expect(el.querySelector('[data-filter="pending"]')?.getAttribute('aria-pressed')).toBe('true');
  });

  it('"has dues" chip keeps only approved members with due installments', () => {
    const { fixture, cmp, el } = setup([
      member(1, 'approved', 2),
      member(2, 'approved', 0),
      member(3, 'pending', 0),
    ]);
    cmp.toggleDueOnly();
    fixture.detectChanges();
    const rows = el.querySelectorAll('tbody tr[data-member-row]');
    expect(rows.length).toBe(1);
    expect(rows[0].textContent).toContain('Member 1');
  });

  it('paginates 20 rows per page and resets to page 1 when a filter changes', () => {
    const rows = Array.from({ length: 25 }, (_, i) => member(i + 1));
    const { fixture, cmp, el } = setup(rows);
    expect(el.querySelectorAll('tbody tr[data-member-row]').length).toBe(20);
    expect(cmp.rangeStart()).toBe(1);
    expect(cmp.rangeEnd()).toBe(20);

    cmp.goToPage(1);
    fixture.detectChanges();
    expect(el.querySelectorAll('tbody tr[data-member-row]').length).toBe(5);
    expect(cmp.rangeStart()).toBe(21);
    expect(cmp.rangeEnd()).toBe(25);

    cmp.goToPage(1); // already last page: stays
    expect(cmp.page()).toBe(2);

    cmp.setStatus('approved');
    expect(cmp.page()).toBe(1);
  });

  it('shows an empty state when filters match nothing', () => {
    const { fixture, cmp, el } = setup([member(1, 'approved')]);
    cmp.setStatus('rejected');
    fixture.detectChanges();
    expect(el.querySelector('app-empty-state')).not.toBeNull();
  });

  it('opens the detail drawer when a row is clicked', () => {
    const { fixture, cmp, el } = setup([member(7)]);
    (el.querySelector('tbody tr[data-member-row]') as HTMLElement).click();
    fixture.detectChanges();
    expect(cmp.viewMemberId()).toBe('7');
  });

  it('shows a retry error state when loading fails', () => {
    const failing = vi.fn(() => throwError(() => new Error('boom')));
    const { el } = setup([], failing as never);
    expect(el.querySelector('[data-testid="members-error"]')).not.toBeNull();
  });
});
