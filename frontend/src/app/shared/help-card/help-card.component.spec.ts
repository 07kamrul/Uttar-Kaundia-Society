import { signal } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import bn from '../../../../public/i18n/bn.json';
import { HelplineService, type Helpline } from '../../core/services/helpline.service';
import { HelpCardComponent } from './help-card.component';

describe('HelpCardComponent', () => {
  const helpline = signal<Helpline>({
    phone: null,
    whatsapp: null,
    hoursText: null,
    enabled: false,
  });
  const ensureLoaded = vi.fn();

  function create(): ComponentFixture<HelpCardComponent> {
    TestBed.configureTestingModule({
      providers: [
        provideTranslateService(),
        { provide: HelplineService, useValue: { helpline, ensureLoaded } },
      ],
    });
    const translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
    const fixture = TestBed.createComponent(HelpCardComponent);
    fixture.componentRef.setInput('titleKey', 'registration.help.title');
    fixture.componentRef.setInput('bodyKey', 'registration.help.body');
    fixture.detectChanges();
    return fixture;
  }

  beforeEach(() => {
    TestBed.resetTestingModule();
    ensureLoaded.mockClear();
  });

  it('loads the helpline and renders nothing while no number is set', () => {
    helpline.set({ phone: null, whatsapp: null, hoursText: null, enabled: false });
    const fixture = create();
    expect(ensureLoaded).toHaveBeenCalledTimes(1);
    expect((fixture.nativeElement as HTMLElement).querySelector('section')).toBeNull();
  });

  it('shows the title, text and a call link with the number', () => {
    helpline.set({
      phone: '+8801711111111',
      whatsapp: null,
      hoursText: 'সকাল ১০টা',
      enabled: true,
    });
    const root = create().nativeElement as HTMLElement;
    expect(root.textContent).toContain('সাহায্য');
    expect(root.textContent).toContain('সকাল ১০টা');
    const call = root.querySelector('[data-testid="help-card-call"]') as HTMLAnchorElement;
    expect(call.getAttribute('href')).toBe('tel:+8801711111111');
    expect(call.textContent).toContain('ফোন করুন');
  });
});
