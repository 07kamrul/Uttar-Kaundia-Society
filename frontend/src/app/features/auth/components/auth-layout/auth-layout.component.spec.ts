import { Component } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { AuthLayoutComponent } from './auth-layout.component';

@Component({
  standalone: true,
  imports: [AuthLayoutComponent],
  template: `<app-auth-layout><form data-testid="projected-form">Hello</form></app-auth-layout>`,
})
class HostComponent {}

describe('AuthLayoutComponent', () => {
  let fixture: ComponentFixture<HostComponent>;
  let el: HTMLElement;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [HostComponent],
      providers: [provideTranslateService()],
    }).compileComponents();
    fixture = TestBed.createComponent(HostComponent);
    fixture.detectChanges();
    el = fixture.nativeElement as HTMLElement;
  });

  it('projects content inside the form card', () => {
    const projected = el.querySelector('[data-testid="projected-form"]');
    expect(projected).not.toBeNull();
    expect(projected!.closest('.form-card')).not.toBeNull();
    expect(projected!.textContent).toContain('Hello');
  });

  it('renders the three trust points in the brand panel', () => {
    const items = el.querySelectorAll('.brand-panel .trust-list li');
    expect(items.length).toBe(3);
    const text = Array.from(items).map((i) => i.textContent!.trim());
    expect(text).toEqual([
      'auth.brand.secureLogin',
      'auth.brand.dataSafe',
      'auth.brand.duesAnytime',
    ]);
  });

  it('renders brand name, title and organisation keys', () => {
    const panel = el.querySelector('.brand-panel')!;
    expect(panel.textContent).toContain('brand.name');
    expect(panel.textContent).toContain('auth.brand.title');
    expect(panel.textContent).toContain('brand.org');
  });

  it('shows the card logo with a translated alt and a decorative brand logo', () => {
    const card = el.querySelector<HTMLImageElement>('.card-logo')!;
    expect(card.getAttribute('src')).toBe('/images/logo.jpeg');
    expect(card.getAttribute('alt')).toBe('auth.login.logoAlt');
    expect(el.querySelector('.brand-logo')!.getAttribute('alt')).toBe('');
  });

  it('hides the decorative art from assistive tech', () => {
    expect(el.querySelector('svg.brand-art')!.getAttribute('aria-hidden')).toBe('true');
  });
});
