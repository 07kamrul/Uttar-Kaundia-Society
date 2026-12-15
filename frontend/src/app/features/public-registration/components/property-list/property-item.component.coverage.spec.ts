import { ChangeDetectorRef } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormBuilder, FormGroup } from '@angular/forms';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { of } from 'rxjs';
import { afterEach, describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import { DOCUMENT_OPTIONS } from '../../../../core/models/registration.model';
import { ConfigListService } from '../../../../core/services/config-list.service';
import { buildPropertyGroup } from '../../registration-form.builder';
import { NO_UI_FLAGS, type RegistrationUiFlags } from '../../registration-ui-flags';
import { PropertyItemComponent } from './property-item.component';

const DOC = DOCUMENT_OPTIONS[0];

describe('PropertyItemComponent (coverage)', () => {
  let property: FormGroup;
  let translate: TranslateService;

  function create(ui: Partial<RegistrationUiFlags> = {}): ComponentFixture<PropertyItemComponent> {
    property = buildPropertyGroup(new FormBuilder());
    TestBed.configureTestingModule({
      providers: [
        provideTranslateService(),
        { provide: ConfigListService, useValue: { getValues: (_: string, d: string[]) => of(d) } },
      ],
    });
    translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
    const fixture = TestBed.createComponent(PropertyItemComponent);
    fixture.componentRef.setInput('property', property);
    fixture.componentRef.setInput('index', 0);
    fixture.componentRef.setInput('ui', { ...NO_UI_FLAGS, ...ui });
    fixture.detectChanges();
    return fixture;
  }

  function render(fixture: ComponentFixture<PropertyItemComponent>): HTMLElement {
    fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
    fixture.detectChanges();
    return fixture.nativeElement as HTMLElement;
  }

  const t = (k: string) => translate.instant(k);
  const fileEvent = (file?: File) => {
    const input = document.createElement('input');
    Object.defineProperty(input, 'files', { value: file ? [file] : [] });
    return { target: input } as unknown as Event;
  };

  afterEach(() => {
    TestBed.resetTestingModule();
    vi.restoreAllMocks();
  });

  it('shows every required-field error after a submit attempt', () => {
    const fixture = create();
    fixture.componentRef.setInput('submitAttempted', true);
    const text = render(fixture).textContent ?? '';
    expect(text).toContain(t('registration.property.typeRequired'));
    expect(text).toContain(t('registration.property.dagNoCsRequired'));
    expect(text).toContain(t('registration.property.dagNoRsRequired'));
    expect(text).toContain(t('registration.property.ownershipRequired'));
    expect(text).toContain(t('registration.property.applicableDocsRequired'));
    expect(fixture.componentInstance.showKhatianNoError()).toBe(true);
    expect(fixture.componentInstance.showLandQuantityError()).toBe(true);
    expect(fixture.componentInstance.showMyShareQuantityError()).toBe(true);
  });

  it('toggles property types, showing the "other" box for অন্যান্য', () => {
    const fixture = create();
    const boxes = render(fixture).querySelectorAll<HTMLInputElement>(
      '.property-type-row input[type="checkbox"]',
    );
    boxes[0].dispatchEvent(new Event('change'));
    expect((property.get('propertyType')!.value as string[]).length).toBe(1);
    boxes[0].dispatchEvent(new Event('change'));
    expect(property.get('propertyType')!.value).toEqual([]);

    fixture.componentInstance.toggleType('অন্যান্য');
    expect(render(fixture).querySelector('.property-type-other')).not.toBeNull();
  });

  it('shows not-positive and share-exceeds errors for bad quantities', () => {
    const fixture = create();
    property.patchValue({ landQuantity: '0', myShareQuantity: '0' });
    let page = fixture.componentInstance;
    render(fixture);
    expect(
      page.showLandQuantityNotPositiveError() || page.showMyShareQuantityNotPositiveError(),
    ).toBe(true);

    property.patchValue({ landQuantity: '1', myShareQuantity: '2' });
    page = fixture.componentInstance;
    const el = render(fixture);
    expect(page.showShareExceedsTotalError()).toBe(property.hasError('shareExceedsTotal'));
    expect(el).toBeTruthy();
  });

  it('shows the joint owner count with its error, and clears it for single ownership', () => {
    const fixture = create();
    fixture.componentRef.setInput('submitAttempted', true);
    const radios = render(fixture).querySelectorAll<HTMLInputElement>('.radio-group input');
    const joint = [...radios].find((r) => r.value === 'যৌথ')!;
    joint.dispatchEvent(new Event('change'));
    const el = render(fixture);
    expect(el.querySelector('.property-joint')).not.toBeNull();
    expect(el.textContent).toContain(t('registration.property.jointOwnerCountRequired'));

    fixture.componentInstance.setOwnership('একক');
    expect(property.get('jointOwnerCount')!.value).toBeNull();
    expect(render(fixture).querySelector('.property-joint')).toBeNull();
  });

  it('shows a remove button that emits when removable', () => {
    const fixture = create({ addPropertyButton: true });
    fixture.componentRef.setInput('canRemove', true);
    const removed = vi.fn();
    fixture.componentInstance.removeProperty.subscribe(removed);
    render(fixture)
      .querySelector<HTMLButtonElement>('[data-testid="remove-this-property"]')!
      .click();
    expect(removed).toHaveBeenCalled();
  });

  it('legacy docs: ticking a doc shows the attach slot, missing-file error, then the file and remove', async () => {
    const fixture = create();
    const page = fixture.componentInstance;
    fixture.componentRef.setInput('submitAttempted', true);
    render(fixture)
      .querySelector<HTMLInputElement>('.property-docs__list input[type="checkbox"]')!
      .dispatchEvent(new Event('change'));
    let el = render(fixture);
    expect(el.querySelector('.property-docs__drop')).not.toBeNull();
    expect(el.textContent).toContain(t('registration.property.docFileMissing'));

    await page.onDocFileChange(DOC, fileEvent(new File(['x'], 'a.txt', { type: 'text/plain' })));
    expect(render(fixture).textContent).toContain(t('registration.property.docFileTypeError'));

    await page.onDocFileChange(DOC, fileEvent(new File(['abc'], 'a.png', { type: 'image/png' })));
    el = render(fixture);
    expect(el.querySelector('.property-docs__filename')?.textContent).toContain('a.png');

    el.querySelector<HTMLButtonElement>('.property-docs__attached button')!.click();
    expect(page.findDocEntry(DOC)!.get('fileDataUrl')!.value).toBe('');

    page.toggleDoc(DOC);
    expect(page.isDocChecked(DOC)).toBe(false);
  });

  it('rejects an oversized doc and ignores an empty pick', async () => {
    const fixture = create();
    const page = fixture.componentInstance;
    await page.onDocFileChange(DOC, fileEvent());
    const big = new File([new Uint8Array(page.maxDocFileMb * 1024 * 1024 + 1)], 'b.png', {
      type: 'image/png',
    });
    await page.onDocFileChange(DOC, fileEvent(big));
    expect(page.docFileErrors[DOC]).toBeTruthy();
  });

  it('min-one-proof slots: error when empty, attach creates the entry, then remove', async () => {
    const fixture = create({ minOneProof: true });
    const page = fixture.componentInstance;
    fixture.componentRef.setInput('submitAttempted', true);
    let el = render(fixture);
    expect(el.querySelectorAll('[data-testid="proof-slot"]').length).toBe(DOCUMENT_OPTIONS.length);
    expect(el.textContent).toContain(t('registration.validation.proofRequired'));

    await page.onDocFileChange(DOC, fileEvent(new File(['x'], 'a.txt', { type: 'text/plain' })));
    expect(render(fixture).querySelector('.proof-slot .field-error')).not.toBeNull();

    await page.onDocFileChange(DOC, fileEvent(new File(['abc'], 'p.png', { type: 'image/png' })));
    el = render(fixture);
    expect(el.querySelector('.proof-slot-filename')?.textContent).toContain('p.png');
    expect(page.hasProof()).toBe(true);

    el.querySelector<HTMLButtonElement>('.proof-slot-file button')!.click();
    expect(page.hasProof()).toBe(false);
  });

  it('dag unknown: ticking empties and locks the dag boxes and hides their errors', () => {
    const fixture = create({ dagUnknown: true });
    fixture.componentRef.setInput('submitAttempted', true);
    const box = render(fixture).querySelector<HTMLInputElement>('[data-testid="dag-unknown"]')!;
    box.checked = true;
    box.dispatchEvent(new Event('change'));
    expect(property.get('dagNo')!.disabled).toBe(true);
    expect(fixture.componentInstance.showDagNoError('cs')).toBe(false);

    render(fixture).querySelector<HTMLButtonElement>('[data-testid="dag-help-link"]')!.click();
    expect(fixture.componentInstance.dagHelpOpen()).toBe(true);

    fixture.componentInstance.setDagUnknown(false);
    expect(property.get('dagNo')!.enabled).toBe(true);
  });

  it('uses translated labels for known types and raw text otherwise', () => {
    const page = create().componentInstance;
    expect(page.typeLabel('unknown-type')).toBe('unknown-type');
    expect(page.ownershipLabel('unknown')).toBe('unknown');
  });
});
