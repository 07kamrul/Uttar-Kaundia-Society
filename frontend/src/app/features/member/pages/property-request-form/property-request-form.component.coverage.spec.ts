import { ChangeDetectorRef } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { ActivatedRoute, convertToParamMap, Router } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import { PROPERTY_TYPES } from '../../../../core/models/registration.model';
import { ConfigListService } from '../../../../core/services/config-list.service';
import {
  MemberService,
  type MemberProfile,
  type MemberProperty,
} from '../../../../core/services/member.service';
import { PropertyRequestFormComponent } from './property-request-form.component';

function property(overrides: Partial<MemberProperty> = {}): MemberProperty {
  return {
    id: 5,
    propertyType: ['অন্যান্য'],
    propertyTypeOther: 'Pond',
    khatianNo: 'K1',
    dagNoCs: '10',
    dagNoRs: '20',
    holdingNumber: 'H1',
    landQuantity: '5',
    myShareQuantity: '2.5',
    ownership: 'যৌথ',
    jointOwnerCount: 3,
    coOwners: [],
    applicableDocs: [
      { id: 1, docType: 'খতিয়ান/পর্চা', filePath: 'uploads/a.pdf' },
      { id: 2, docType: 'other', filePath: undefined },
    ],
    ...overrides,
  };
}

interface Options {
  propertyId?: string;
  profile?: () => Observable<MemberProfile>;
  create?: () => Observable<unknown>;
}

function setup(opts: Options = {}) {
  const memberService = {
    getProfile: vi.fn(
      opts.profile ?? (() => of({ properties: [property()] } as unknown as MemberProfile)),
    ),
    createPropertyRequest: vi.fn(opts.create ?? (() => of({}))),
  };
  const router = { navigate: vi.fn() };
  TestBed.configureTestingModule({
    imports: [PropertyRequestFormComponent],
    providers: [
      provideTranslateService(),
      { provide: MemberService, useValue: memberService },
      { provide: Router, useValue: router },
      { provide: ConfigListService, useValue: { getValues: () => of(PROPERTY_TYPES) } },
      {
        provide: ActivatedRoute,
        useValue: {
          snapshot: {
            paramMap: convertToParamMap(opts.propertyId ? { propertyId: opts.propertyId } : {}),
          },
        },
      },
    ],
  });
  const fixture = TestBed.createComponent(PropertyRequestFormComponent);
  fixture.detectChanges();
  return {
    fixture,
    component: fixture.componentInstance,
    el: fixture.nativeElement as HTMLElement,
    memberService,
    router,
  };
}

function rerender(fixture: ComponentFixture<PropertyRequestFormComponent>): void {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

function fileEvent(file: File | undefined): Event {
  return { target: { files: file ? [file] : [], value: 'x' } } as unknown as Event;
}

function fillValid(c: PropertyRequestFormComponent): void {
  c.propertyType = [PROPERTY_TYPES[0]];
  c.khatianNo = ' K ';
  c.dagNoCs = '1';
  c.dagNoRs = '2';
  c.landQuantity = '3';
  c.myShareQuantity = '1';
  c.ownership = 'একক';
}

afterEach(() => {
  vi.useRealTimers();
  vi.restoreAllMocks();
});

describe('PropertyRequestFormComponent edit mode loading', () => {
  it('shows the loader while the profile loads', () => {
    const { el } = setup({ propertyId: '5', profile: () => NEVER });
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('shows a load error when the profile fails', () => {
    const { el } = setup({ propertyId: '5', profile: () => throwError(() => new Error('x')) });
    expect(el.textContent).toContain('member.profile.loadError');
  });

  it('shows not-found when the property is missing', () => {
    const { el } = setup({ propertyId: '404' });
    expect(el.textContent).toContain('member.propertyRequests.errors.propertyNotFound');
  });

  it('prefills the form, other-type input, joint count and existing docs', () => {
    const { el, component, fixture } = setup({ propertyId: '5' });
    expect(component.mode).toBe('edit');
    expect(component.khatianNo).toBe('K1');
    expect(el.querySelector('.pr-other-input')).not.toBeNull();
    expect(el.querySelector('#pr-jointOwnerCount')).not.toBeNull();
    expect(el.querySelectorAll('.pr-existing-doc').length).toBe(2);
    expect(el.querySelectorAll('.pr-doc-pill').length).toBe(1);
    component.existingDocs = [{ ...component.existingDocs[0], keep: false }];
    rerender(fixture);
    expect(el.querySelector('.pr-doc-dropped')).not.toBeNull();
  });

  it('prefills defaults for a sparse property and shows no existing docs', () => {
    const sparse = {
      id: 5,
      propertyType: [],
      coOwners: [],
      applicableDocs: [],
    } as unknown as MemberProperty;
    const { el, component } = setup({
      propertyId: '5',
      profile: () => of({ properties: [sparse] } as unknown as MemberProfile),
    });
    expect(component.khatianNo).toBe('');
    expect(component.jointOwnerCount).toBeNull();
    expect(el.textContent).toContain('member.propertyRequests.noExistingDocs');
  });
});

describe('PropertyRequestFormComponent validation', () => {
  it('shows every required error on empty submit', () => {
    const { el, component, fixture, memberService } = setup();
    component.submit();
    rerender(fixture);
    expect(memberService.createPropertyRequest).not.toHaveBeenCalled();
    expect(el.querySelectorAll('.field-error').length).toBe(7);
  });

  it('shows invalid-number errors and the joint count error', () => {
    const { el, component, fixture } = setup();
    fillValid(component);
    component.landQuantity = 'abc';
    component.myShareQuantity = '0';
    component.ownership = 'যৌথ';
    component.jointOwnerCount = 1.5;
    component.submit();
    rerender(fixture);
    const text = el.textContent ?? '';
    expect(text).toContain('registration.property.landQuantityInvalid');
    expect(text).toContain('registration.property.myShareQuantityInvalid');
    expect(text).toContain('registration.property.jointOwnerCountRequired');
  });

  it('toggles property types on and off through the checkboxes', () => {
    const { el, component, fixture } = setup();
    const box = el.querySelector<HTMLInputElement>('.checkbox-row input')!;
    box.dispatchEvent(new Event('change'));
    expect(component.isTypeChecked(PROPERTY_TYPES[0])).toBe(true);
    box.dispatchEvent(new Event('change'));
    rerender(fixture);
    expect(component.propertyType).toEqual([]);
  });

  it('labels unknown types and ownerships with their raw value', () => {
    const { component } = setup();
    expect(component.typeLabel('zzz')).toBe('zzz');
    expect(component.ownershipLabel('zzz')).toBe('zzz');
  });
});

describe('PropertyRequestFormComponent new documents', () => {
  it('adds, validates, renders and removes document rows', () => {
    const { el, component, fixture } = setup();
    (el.querySelector('.pr-add-btn') as HTMLButtonElement).click();
    component.addNewDoc();
    component.onNewDocFileChange(0, fileEvent(new File(['x'], 'a.txt', { type: 'text/plain' })));
    const big = new File(['x'], 'b.pdf', { type: 'application/pdf' });
    Object.defineProperty(big, 'size', { value: 11 * 1024 * 1024 });
    component.onNewDocFileChange(1, fileEvent(big));
    component.onNewDocFileChange(1, fileEvent(undefined));
    rerender(fixture);
    expect(component.newDocs[0].error).toBe('registration.property.docFileTypeError');
    expect(component.newDocs[1].error).toBe('registration.property.docFileSizeError');
    expect(el.querySelectorAll('.pr-row-error').length).toBe(2);
    (el.querySelector('.pr-remove-btn') as HTMLButtonElement).click();
    expect(component.newDocs.length).toBe(1);
  });

  it('flags incomplete rows after a submit attempt', () => {
    const { el, component, fixture } = setup();
    fillValid(component);
    component.addNewDoc();
    component.submit();
    rerender(fixture);
    expect(el.textContent).toContain('member.propertyRequests.docIncomplete');
    expect(component.hasDocErrors()).toBe(true);
  });
});

describe('PropertyRequestFormComponent submit', () => {
  it('submits an add request with a valid new doc then navigates', () => {
    vi.useFakeTimers();
    const { el, component, fixture, memberService, router } = setup();
    fillValid(component);
    component.addNewDoc();
    const file = new File(['x'], 'ok.png', { type: 'image/png' });
    component.onNewDocFileChange(0, fileEvent(file));
    component.newDocs = [{ ...component.newDocs[0], docType: 'খতিয়ান/পর্চা' }];
    rerender(fixture);
    expect(el.querySelector('.pr-file-name')?.textContent).toContain('ok.png');
    component.submit();
    rerender(fixture);
    const arg = memberService.createPropertyRequest.mock.calls[0] as unknown as [
      {
        action: string;
        propertyId?: number;
        payload: Record<string, unknown>;
        newDocFiles: File[];
      },
    ];
    expect(arg[0].action).toBe('add');
    expect(arg[0].propertyId).toBeUndefined();
    expect(arg[0].payload['khatianNo']).toBe('K');
    expect(arg[0].payload['jointOwnerCount']).toBeNull();
    expect(arg[0].payload['propertyTypeOther']).toBeNull();
    expect(arg[0].newDocFiles).toEqual([file]);
    expect(el.querySelector('.success-box')).not.toBeNull();
    vi.advanceTimersByTime(1200);
    expect(router.navigate).toHaveBeenCalledWith(['/profile']);
  });

  it('submits an edit request keeping existing docs with paths', () => {
    const { component, memberService } = setup({ propertyId: '5' });
    component.submit();
    const arg = memberService.createPropertyRequest.mock.calls[0] as unknown as [
      { action: string; propertyId?: number; payload: Record<string, unknown> },
    ];
    expect(arg[0].action).toBe('edit');
    expect(arg[0].propertyId).toBe(5);
    expect(arg[0].payload['jointOwnerCount']).toBe(3);
    expect(arg[0].payload['docs']).toEqual([
      { docType: 'খতিয়ান/পর্চা', keepPath: 'uploads/a.pdf' },
    ]);
  });

  it.each([
    [{ error: { detail: 'Duplicate' } }, 'Duplicate'],
    [{ error: { detail: { message: 'Invalid', errors: 'khatian' } } }, 'Invalid: khatian'],
    [{ error: { detail: { message: 'Invalid' } } }, 'Invalid'],
    [{ error: { detail: { foo: 1 } } }, 'member.propertyRequests.errors.submitFailed'],
    [null, 'member.propertyRequests.errors.submitFailed'],
  ])('shows submit error for %o', (err, expected) => {
    const { el, component, fixture } = setup({ create: () => throwError(() => err) });
    fillValid(component);
    component.submit();
    rerender(fixture);
    expect(component.submitError).toBe(expected);
    expect(el.querySelector('[role="alert"]')?.textContent).toContain(expected);
  });

  it('navigates back to the profile from the header button', () => {
    const { el, router } = setup();
    (el.querySelector('.pr-form-actions .btn-secondary') as HTMLButtonElement).click();
    expect(router.navigate).toHaveBeenCalledWith(['/profile']);
  });
});
