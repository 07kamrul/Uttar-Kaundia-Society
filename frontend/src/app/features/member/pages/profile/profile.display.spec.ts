import { signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { provideHttpClientTesting } from '@angular/common/http/testing';
import { Router, provideRouter } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { of } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import { AuthService } from '../../../../core/services/auth.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { MemberService, type MemberProfile } from '../../../../core/services/member.service';
import { ThemeService } from '../../../../core/services/theme.service';
import { ProfileComponent } from './profile.component';

const PROFILE = {
  memberId: 'UKAMKS-1',
  status: 'approved',
  fullName: 'Test',
  fatherOrHusband: 'F',
  mother: 'M',
  dob: '2000-01-01',
  mobile: '+8801712345678',
  showInNeighbourDirectory: true,
  properties: [],
  nominees: [],
} as MemberProfile;

function create(fiveAreas: boolean) {
  const toggle = vi.fn();
  const logout = vi.fn();
  TestBed.configureTestingModule({
    imports: [ProfileComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      provideHttpClient(),
      provideHttpClientTesting(),
      {
        provide: MemberService,
        useValue: { getProfile: () => of(PROFILE), getPropertyRequests: () => of([]) },
      },
      {
        provide: FeatureFlagService,
        useValue: { isEnabled: (k: string) => fiveAreas && k === 'nav_five_areas' },
      },
      { provide: ThemeService, useValue: { theme: signal('light'), toggle } },
      {
        provide: AuthService,
        useValue: {
          role: 'member',
          hasAnyPermission: () => true,
          hasPermission: () => true,
          logout,
        },
      },
    ],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const navigate = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
  const f = TestBed.createComponent(ProfileComponent);
  f.detectChanges();
  return { el: f.nativeElement as HTMLElement, toggle, logout, navigate, f };
}

describe('ProfileComponent display section (nav_five_areas)', () => {
  it('has no display section while the flag is off', () => {
    expect(create(false).el.querySelector('[data-testid="display-card"]')).toBeNull();
  });

  it('shows "প্রদর্শন" with a light | dark theme switch that changes the theme', () => {
    const { el, toggle, f } = create(true);
    const card = el.querySelector('[data-testid="display-card"]') as HTMLElement;
    expect(card.textContent).toContain('প্রদর্শন');
    const light = card.querySelector('[data-testid="theme-light"]') as HTMLButtonElement;
    const dark = card.querySelector('[data-testid="theme-dark"]') as HTMLButtonElement;
    expect(light.getAttribute('aria-checked')).toBe('true');
    expect(dark.textContent).toContain('গাঢ় থিম');
    light.click();
    expect(toggle).not.toHaveBeenCalled();
    dark.click();
    f.detectChanges();
    expect(toggle).toHaveBeenCalledTimes(1);
  });

  it('offers the language switch inside "প্রদর্শন"', () => {
    const { el } = create(true);
    const card = el.querySelector('[data-testid="display-card"]') as HTMLElement;
    expect(card.querySelector('[data-testid="lang-bn"]')?.textContent?.trim()).toBe('বাংলা');
    expect(card.querySelector('[data-testid="lang-en"]')?.textContent?.trim()).toBe('English');
  });

  it('has a "নিরাপত্তা" card whose "বের হোন" button logs out and goes to login', () => {
    const { el, logout, navigate } = create(true);
    const card = el.querySelector('[data-testid="security-card"]') as HTMLElement;
    expect(card.textContent).toContain('নিরাপত্তা');
    expect(card.querySelector('a[href="/change-password"]')).not.toBeNull();
    const button = card.querySelector('[data-testid="logout-button"]') as HTMLButtonElement;
    expect(button.textContent).toContain('বের হোন');
    button.click();
    expect(logout).toHaveBeenCalled();
    expect(navigate).toHaveBeenCalledWith(['/login']);
  });

  it('links to "আমার সদস্যপদ" and password change from the profile', () => {
    const { el } = create(true);
    const hrefs = [...el.querySelectorAll('[data-testid="profile-link"]')].map((a) =>
      a.getAttribute('href'),
    );
    expect(hrefs).toEqual(['/membership', '/change-password']);
    expect(el.textContent).toContain('আমার সদস্যপদ');
  });

  it('opens the member ID card from the header card', () => {
    const { el, f } = create(false);
    expect(el.querySelector('app-id-card-modal')).toBeNull();
    const button = el.querySelector('[data-testid="profile-idcard-btn"]') as HTMLButtonElement;
    expect(button.textContent).toContain('আইডি কার্ড');
    button.click();
    f.detectChanges();
    expect(el.querySelector('app-id-card-modal')).not.toBeNull();
  });
});
