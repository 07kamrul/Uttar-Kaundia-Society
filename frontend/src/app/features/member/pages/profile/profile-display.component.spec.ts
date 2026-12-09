import { signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { Router, provideRouter } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { AuthService } from '../../../../core/services/auth.service';
import { DataSaverService } from '../../../../core/services/data-saver.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { LanguageService } from '../../../../core/services/language.service';
import { TextSizeService } from '../../../../core/services/text-size.service';
import { ThemeService } from '../../../../core/services/theme.service';
import { ProfileDisplayComponent } from './profile-display.component';

interface Opts {
  role?: string | null;
  canViewOwn?: boolean;
  theme?: 'light' | 'dark';
  lang?: 'bn' | 'en';
}

function create(opts: Opts = {}) {
  const toggle = vi.fn();
  const setLang = vi.fn();
  const setEnabled = vi.fn();
  const setSize = vi.fn();
  const logout = vi.fn();
  TestBed.configureTestingModule({
    imports: [ProfileDisplayComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: FeatureFlagService, useValue: { isEnabled: () => true } },
      { provide: ThemeService, useValue: { theme: signal(opts.theme ?? 'light'), toggle } },
      { provide: LanguageService, useValue: { lang: signal(opts.lang ?? 'bn'), setLang } },
      { provide: TextSizeService, useValue: { size: signal('md'), setSize } },
      { provide: DataSaverService, useValue: { enabled: signal(false), setEnabled } },
      {
        provide: AuthService,
        useValue: {
          role: opts.role === undefined ? 'member' : opts.role,
          hasAnyPermission: () => opts.canViewOwn ?? true,
          logout,
        },
      },
    ],
  });
  const navigate = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
  const fixture = TestBed.createComponent(ProfileDisplayComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  const q = <T extends HTMLElement>(id: string) => el.querySelector(`[data-testid="${id}"]`) as T;
  return { fixture, el, q, toggle, setLang, setEnabled, setSize, logout, navigate };
}

describe('ProfileDisplayComponent', () => {
  afterEach(() => TestBed.resetTestingModule());

  it('only toggles the theme when a different mode is chosen', () => {
    const { q, toggle } = create({ theme: 'dark' });
    q('theme-dark').click();
    expect(toggle).not.toHaveBeenCalled();
    q('theme-light').click();
    expect(toggle).toHaveBeenCalledTimes(1);
  });

  it('marks the active theme and language with aria-checked', () => {
    const { q } = create({ theme: 'dark', lang: 'en' });
    expect(q('theme-dark').getAttribute('aria-checked')).toBe('true');
    expect(q('theme-light').getAttribute('aria-checked')).toBe('false');
    expect(q('lang-en').getAttribute('aria-checked')).toBe('true');
    expect(q('lang-bn').getAttribute('aria-checked')).toBe('false');
  });

  it('switches language only when a different one is chosen', () => {
    const { q, setLang } = create({ lang: 'bn' });
    q('lang-bn').click();
    expect(setLang).not.toHaveBeenCalled();
    q('lang-en').click();
    expect(setLang).toHaveBeenCalledWith('en');
  });

  it('forwards the chosen text size to TextSizeService', () => {
    const { q, setSize } = create();
    q('text-size-lg').click();
    expect(setSize).toHaveBeenCalledWith('lg');
  });

  it('flips data saver from its current value', () => {
    const { q, setEnabled } = create();
    (q('data-saver-toggle').querySelector('input') as HTMLInputElement).click();
    expect(setEnabled).toHaveBeenCalledWith(true);
  });

  it('shows membership and password links to a member', () => {
    const { el } = create();
    const hrefs = [...el.querySelectorAll('[data-testid="profile-link"]')].map((a) =>
      a.getAttribute('href'),
    );
    expect(hrefs).toEqual(['/membership', '/change-password']);
  });

  it('hides the membership card for non-member roles but keeps change-password', () => {
    const { el } = create({ role: 'admin' });
    const hrefs = [...el.querySelectorAll('[data-testid="profile-link"]')].map((a) =>
      a.getAttribute('href'),
    );
    expect(hrefs).toEqual(['/change-password']);
    expect(el.querySelector('#profileAccountTitle')).toBeNull();
  });

  it('hides every profile link when the user lacks the permission or has no role', () => {
    expect(
      create({ canViewOwn: false }).el.querySelectorAll('[data-testid="profile-link"]'),
    ).toHaveLength(0);
  });

  it('always offers logout, which clears the session then navigates to /login', () => {
    const { q, logout, navigate } = create({ canViewOwn: false });
    q('logout-button').click();
    expect(logout).toHaveBeenCalledTimes(1);
    expect(navigate).toHaveBeenCalledWith(['/login']);
    expect(logout.mock.invocationCallOrder[0]).toBeLessThan(navigate.mock.invocationCallOrder[0]);
  });
});
