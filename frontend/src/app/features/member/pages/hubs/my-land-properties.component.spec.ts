import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import {
  MemberService,
  type MemberProfile,
  type MemberProperty,
  type MemberPropertyRequest,
} from '../../../../core/services/member.service';
import { MyLandPropertiesComponent } from './my-land-properties.component';

function property(overrides: Partial<MemberProperty> = {}): MemberProperty {
  return {
    id: 1,
    propertyType: ['প্লট'],
    khatianNo: '1234',
    dagNoCs: '567',
    dagNoRs: '890',
    landQuantity: '5 শতাংশ',
    myShareQuantity: '5 শতাংশ',
    jointOwnerCount: 1,
    coOwners: [],
    applicableDocs: [],
    ...overrides,
  };
}

function setup(opts: {
  properties?: MemberProperty[];
  profileError?: boolean;
  requests?: MemberPropertyRequest[] | 'error';
}) {
  const profile = {
    memberId: 'UK-1',
    status: 'approved',
    properties: opts.properties ?? [],
  } as unknown as MemberProfile;
  TestBed.configureTestingModule({
    imports: [MyLandPropertiesComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      {
        provide: MemberService,
        useValue: {
          getProfile: () => (opts.profileError ? throwError(() => new Error('x')) : of(profile)),
          getPropertyRequests: () =>
            opts.requests === 'error' ? throwError(() => new Error('x')) : of(opts.requests ?? []),
        },
      },
    ],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const f = TestBed.createComponent(MyLandPropertiesComponent);
  f.detectChanges();
  return { f, el: f.nativeElement as HTMLElement };
}

const cards = (el: HTMLElement) =>
  [...el.querySelectorAll('[data-testid="property-card"]')] as HTMLElement[];

describe('MyLandPropertiesComponent', () => {
  it('renders one card per property with khatian, dag CS/RS, area, share and co-owners', () => {
    const { el } = setup({ properties: [property(), property({ id: 2, khatianNo: '777' })] });
    expect(cards(el).length).toBe(2);
    const text = cards(el)[0].textContent ?? '';
    expect(text).toContain('খতিয়ান নং');
    expect(text).toContain('1234');
    expect(text).toContain('567');
    expect(text).toContain('890');
    expect(text).toContain('5 শতাংশ');
    expect(text).toContain('শরিক');
    expect(text).toContain('প্লট');
  });

  it('shows "অনুমোদিত" with an icon for a complete property', () => {
    const { el } = setup({ properties: [property()] });
    const chip = cards(el)[0].querySelector('[data-testid="property-status"]') as HTMLElement;
    expect(chip.textContent).toContain('অনুমোদিত');
    expect(chip.querySelector('app-icon')).not.toBeNull();
  });

  it('shows "যাচাই চলছে" while a request for the property is pending', () => {
    const { el } = setup({
      properties: [property()],
      requests: [
        { id: 9, action: 'edit', propertyId: 1, status: 'pending' } as MemberPropertyRequest,
      ],
    });
    expect(cards(el)[0].querySelector('[data-testid="property-status"]')?.textContent).toContain(
      'যাচাই চলছে',
    );
  });

  it('shows "দাগ নম্বর দরকার" when the property has no dag number', () => {
    const { el } = setup({ properties: [property({ dagNoCs: undefined, dagNoRs: undefined })] });
    expect(cards(el)[0].querySelector('[data-testid="property-status"]')?.textContent).toContain(
      'দাগ নম্বর দরকার',
    );
  });

  it('links "সম্পাদনার অনুরোধ" to the property edit request', () => {
    const { el } = setup({ properties: [property({ id: 7 })] });
    const link = cards(el)[0].querySelector('[data-testid="property-edit"]') as HTMLAnchorElement;
    expect(link.textContent).toContain('সম্পাদনার অনুরোধ');
    expect(link.getAttribute('href')).toBe('/property-requests/7/edit');
  });

  it('shows the empty state when the member has no properties', () => {
    const { el } = setup({ properties: [] });
    expect(cards(el).length).toBe(0);
    expect(el.textContent).toContain('এখনো কোনো সম্পত্তি যোগ করা হয়নি');
  });

  it('shows an error with retry when the profile fails to load', () => {
    const { el } = setup({ profileError: true });
    expect(cards(el).length).toBe(0);
    expect(el.querySelector('app-load-error')).not.toBeNull();
  });

  it('still renders properties when the request lookup fails', () => {
    const { el } = setup({ properties: [property()], requests: 'error' });
    expect(cards(el).length).toBe(1);
  });

  it('lists documents with uploaded/missing state and an upload action on missing ones', () => {
    const { el } = setup({
      properties: [
        property({
          id: 3,
          applicableDocs: [
            { id: 1, docType: 'দলিল', filePath: 'a.pdf', fileUrl: '/u/a.pdf' },
            { id: 2, docType: 'খতিয়ান/পর্চা' },
          ],
        }),
      ],
    });
    const docs = el.querySelector('[data-testid="docs-card"]') as HTMLElement;
    expect(docs.textContent).toContain('কাগজপত্র');
    const rows = [...docs.querySelectorAll('[data-testid="doc-row"]')] as HTMLElement[];
    expect(rows.length).toBe(2);
    expect(rows[0].textContent).toContain('জমা আছে');
    expect(rows[0].querySelector('a')).toBeNull();
    expect(rows[1].textContent).toContain('বাকি');
    const upload = rows[1].querySelector('a') as HTMLAnchorElement;
    expect(upload.textContent).toContain('আপলোড করুন');
    expect(upload.getAttribute('href')).toBe('/property-requests/3/edit');
  });

  it('hides the document checklist when no property lists documents', () => {
    const { el } = setup({ properties: [property()] });
    expect(el.querySelector('[data-testid="docs-card"]')).toBeNull();
  });
});
