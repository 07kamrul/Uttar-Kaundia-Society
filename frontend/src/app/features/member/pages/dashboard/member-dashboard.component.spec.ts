import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, throwError, type Observable } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import type { Installment } from '../../../../core/models/admin.model';
import { MemberService, type MemberProfile } from '../../../../core/services/member.service';
import { MemberDashboardComponent } from './member-dashboard.component';

const profile = (overrides: Partial<MemberProfile> = {}): MemberProfile => ({
  memberId: 'M-0001',
  status: 'approved',
  fullName: 'কামরুল হাসান',
  fatherOrHusband: 'পিতা',
  mother: 'মাতা',
  dob: '1990-01-01',
  mobile: '01711111111',
  showInNeighbourDirectory: true,
  properties: [],
  nominees: [],
  ...overrides,
});

const installment = (
  id: string,
  year: number,
  month: number,
  status: Installment['status'],
): Installment => ({
  id,
  year,
  month,
  amount: 500,
  status,
});

function render(
  profile$: Observable<MemberProfile> = of(profile()),
  installments$: Observable<Installment[]> = of([
    installment('1', 2026, 1, 'paid'),
    installment('2', 2026, 2, 'paid'),
    installment('3', 2026, 3, 'due'),
    installment('4', 2025, 12, 'due'),
    installment('5', 2025, 11, 'paid'),
    installment('6', 2025, 10, 'paid'),
    installment('7', 2025, 9, 'paid'),
  ]),
) {
  const getProfile = vi.fn(() => profile$);
  const getInstallments = vi.fn(() => installments$);
  TestBed.configureTestingModule({
    imports: [MemberDashboardComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: MemberService, useValue: { getProfile, getInstallments } },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(MemberDashboardComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return { fixture, el, getProfile, getInstallments };
}

describe('MemberDashboardComponent', () => {
  it('counts paid and due months and builds the recent list newest-first', () => {
    const { fixture, getProfile, getInstallments } = render();
    const c = fixture.componentRef.instance;
    expect(getProfile).toHaveBeenCalled();
    expect(getInstallments).toHaveBeenCalled();
    expect(c.totalCount).toBe(7);
    expect(c.dueCount).toBe(2);
    expect(c.paidCount).toBe(5);
    expect(c.paidPercent).toBe(71);
    // Last 6 months, oldest of the window first.
    expect(c.recentInstallments.map((r) => `${r.id}:${r.status}`)).toEqual([
      '6:paid',
      '5:paid',
      '4:due',
      '1:paid',
      '2:paid',
      '3:due',
    ]);
    expect(c.profile?.fullName).toBe('কামরুল হাসান');
    expect(c.loading).toBe(false);
  });

  it('shows the hero initials and the member id', () => {
    const { fixture, el } = render();
    expect(fixture.componentRef.instance.heroInitials).toBe('কহ');
    expect(el.textContent).toContain('M-0001');
    expect(el.textContent).toContain('কামরুল হাসান');
  });

  it('falls back to ? when there is no profile name yet', () => {
    const { fixture } = render(of(profile({ fullName: '  ' })), of([]));
    expect(fixture.componentRef.instance.heroInitials).toBe('?');
    expect(fixture.componentRef.instance.totalCount).toBe(0);
    expect(fixture.componentRef.instance.paidPercent).toBe(0);
  });

  it('shows the load error when the profile or installments fail', () => {
    const { fixture, el } = render(
      throwError(() => new Error('x')),
      throwError(() => new Error('x')),
    );
    expect(fixture.componentRef.instance.error).toBe('তথ্য লোড করা যায়নি।');
    expect(el.textContent).toContain('তথ্য লোড করা যায়নি');
    expect(fixture.componentRef.instance.loading).toBe(false);
  });
});
