import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, of } from 'rxjs';
import { afterEach, vi } from 'vitest';
import { GovernanceService } from '../../../../core/services/governance.service';
import { EmergencyHelpComponent } from './emergency-help.component';

function setup(constants$: ReturnType<GovernanceService['complaintConstants']>) {
  TestBed.configureTestingModule({
    imports: [EmergencyHelpComponent],
    providers: [
      provideTranslateService(),
      provideRouter([]),
      { provide: GovernanceService, useValue: { complaintConstants: () => constants$ } },
    ],
  });
  const fixture = TestBed.createComponent(EmergencyHelpComponent);
  fixture.detectChanges();
  return fixture.nativeElement as HTMLElement;
}

afterEach(() => vi.restoreAllMocks());

describe('EmergencyHelpComponent', () => {
  it('renders tel links for every emergency contact and all steps', () => {
    const el = setup(
      of({
        anti_retaliation_notice: '',
        land_evidence_checklist: [],
        categories: [],
        emergency_contacts: [
          { key: 'police', number: '999', bn: 'পুলিশ' },
          { key: 'fire', number: '16163', bn: 'ফায়ার' },
        ],
      }),
    );
    const links = el.querySelectorAll<HTMLAnchorElement>('a.contact');
    expect(links.length).toBe(2);
    expect(links[0].getAttribute('href')).toBe('tel:999');
    expect(el.textContent).toContain('emergency.steps.4');
  });

  it('renders no contacts before constants load', () => {
    const el = setup(NEVER);
    expect(el.querySelectorAll('a.contact').length).toBe(0);
  });
});
