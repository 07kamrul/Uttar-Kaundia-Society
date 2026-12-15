import { TestBed } from '@angular/core/testing';
import { Router } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import { GovernanceService } from '../../../../core/services/governance.service';
import { LandProtectionFormComponent } from './land-protection-form.component';

const CONSTANTS = {
  anti_retaliation_notice: 'Safe',
  land_evidence_checklist: ['deed', 'photo'],
  emergency_contacts: [{ key: 'police', number: '999', bn: 'পুলিশ' }],
  categories: [],
};

function setup() {
  const governance = {
    complaintConstants: vi.fn(() => of(CONSTANTS)),
    submitLandComplaint: vi.fn((): Observable<unknown> => of({})),
  };
  const router = { navigate: vi.fn() };
  TestBed.configureTestingModule({
    imports: [LandProtectionFormComponent],
    providers: [
      provideTranslateService(),
      { provide: GovernanceService, useValue: governance },
      { provide: Router, useValue: router },
    ],
  });
  const fixture = TestBed.createComponent(LandProtectionFormComponent);
  fixture.detectChanges();
  return { fixture, component: fixture.componentInstance, el: fixture.nativeElement as HTMLElement, governance, router };
}

function checkEvent(checked: boolean): Event {
  return { target: { checked } } as unknown as Event;
}

afterEach(() => vi.restoreAllMocks());

describe('LandProtectionFormComponent', () => {
  it('renders the evidence checklist from constants', () => {
    const { el } = setup();
    expect(el.textContent).toContain('deed');
    expect(el.querySelector('#evidence')).not.toBeNull();
  });

  it('shows emergency contacts when danger is flagged', () => {
    const { el, component, fixture } = setup();
    component.emergencyDanger = true;
    component.constants.set({ ...CONSTANTS });
    fixture.detectChanges();
    expect(el.querySelector('.danger-card')?.textContent).toContain('999');
  });

  it('toggles evidence items on and off', () => {
    const { component } = setup();
    component.toggleEvidence('deed', checkEvent(true));
    component.toggleEvidence('photo', checkEvent(true));
    component.toggleEvidence('deed', checkEvent(false));
    expect([...component.evidenceSet()]).toEqual(['photo']);
  });

  it('stores the evidence file or null', () => {
    const { component } = setup();
    const file = new File(['x'], 'e.png');
    component.onEvidence({ target: { files: [file] } } as unknown as Event);
    expect(component.evidenceFile).toBe(file);
    component.onEvidence({ target: { files: null } } as unknown as Event);
    expect(component.evidenceFile).toBeNull();
  });

  it('does not submit without disclaimer and consent', () => {
    const { component, governance } = setup();
    component.submit();
    component.model.disclaimer_acknowledged = true;
    component.submit();
    expect(governance.submitLandComplaint).not.toHaveBeenCalled();
  });

  it('submits and navigates to complaints', () => {
    const { component, governance, router } = setup();
    component.model.disclaimer_acknowledged = true;
    component.model.consent = true;
    component.toggleEvidence('deed', checkEvent(true));
    component.submit();
    expect(governance.submitLandComplaint).toHaveBeenCalledWith(
      expect.objectContaining({ emergency_danger: false, evidence_checklist: ['deed'] }),
      null,
    );
    expect(router.navigate).toHaveBeenCalledWith(['/complaints']);
  });

  it.each([
    [422, 'complaintsModule.land.missingFields'],
    [500, 'common.saveFailed'],
  ])('maps submit error %s', (status, key) => {
    const { component, governance, el, fixture } = setup();
    governance.submitLandComplaint.mockReturnValue(throwError(() => ({ status })));
    component.model.disclaimer_acknowledged = true;
    component.model.consent = true;
    component.submit();
    fixture.detectChanges();
    expect(component.formError()).toBe(key);
    expect(component.submitting()).toBe(false);
    expect(el.textContent).toContain(key);
  });
});
