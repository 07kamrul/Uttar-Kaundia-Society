import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormArray, FormBuilder, FormGroup } from '@angular/forms';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { beforeEach, describe, expect, it } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import { buildRegistrationForm, nomineesArray } from '../../registration-form.builder';
import { NomineeListComponent } from './nominee-list.component';

describe('NomineeListComponent', () => {
  let fixture: ComponentFixture<NomineeListComponent>;
  let form: FormGroup;
  let nominees: FormArray;
  let translate: TranslateService;

  function render(): HTMLElement {
    fixture.componentRef.changeDetectorRef.markForCheck();
    fixture.detectChanges();
    return fixture.nativeElement as HTMLElement;
  }

  beforeEach(() => {
    TestBed.configureTestingModule({
      imports: [NomineeListComponent],
      providers: [provideTranslateService()],
    });
    translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
    form = buildRegistrationForm(TestBed.inject(FormBuilder), { roadOptional: false });
    nominees = nomineesArray(form);
    fixture = TestBed.createComponent(NomineeListComponent);
    fixture.componentRef.setInput('form', form);
    fixture.componentRef.setInput('nominees', nominees);
    fixture.detectChanges();
  });

  it('renders one nominee with no errors and an add button', () => {
    const el = render();
    expect(el.querySelector('#nominee0_name')).not.toBeNull();
    expect(el.querySelector('.nom-extra')).toBeNull();
    expect(el.querySelectorAll('.field-error').length).toBe(0);
    expect(el.textContent).toContain(translate.instant('registration.nominee.addMore'));
  });

  it('shows required errors for the first nominee after a submit attempt', () => {
    fixture.componentRef.setInput('submitAttempted', true);
    const el = render();
    expect(el.textContent).toContain(translate.instant('registration.nominee.nameRequired'));
    expect(el.textContent).toContain(translate.instant('registration.nominee.mobileRequired'));
  });

  it('shows the invalid-mobile error for a malformed number', () => {
    fixture.componentRef.setInput('submitAttempted', true);
    nominees.at(0).get('mobile')!.setValue('12');
    nominees.at(0).get('mobile')!.setErrors({ phone: true });
    expect(fixture.componentInstance.mobileInvalid(0)).toBe(true);
    expect(render().textContent).toContain(translate.instant('registration.nominee.mobileInvalid'));
  });

  it('adds extra nominees up to five, shows their errors, and removes them', () => {
    const el = render();
    const add = () =>
      [...el.querySelectorAll<HTMLButtonElement>('button')].find((b) =>
        b.textContent?.includes(translate.instant('registration.nominee.addMore')),
      );
    for (let i = 0; i < 4; i++) {
      add()!.click();
      render();
    }
    expect(nominees.length).toBe(5);
    expect(add()).toBeUndefined();
    fixture.componentInstance.addNominee();
    expect(nominees.length).toBe(5);

    fixture.componentRef.setInput('submitAttempted', true);
    nominees.at(1).patchValue({ name: 'ক', mobile: '12' });
    nominees.at(1).get('mobile')!.setErrors({ phone: true });
    render();
    expect(el.querySelectorAll('.nom-card--extra').length).toBe(4);
    expect(el.textContent).toContain(translate.instant('registration.nominee.mobileInvalid'));

    el.querySelector<HTMLButtonElement>('.nom-card--extra .reg-text-btn-danger')!.click();
    expect(nominees.length).toBe(4);
  });

  it('never removes the last nominee', () => {
    fixture.componentInstance.removeNominee(0);
    expect(nominees.length).toBe(1);
  });

  it('copies the urgent contact into the first nominee and locks it, then unlocks', () => {
    form.patchValue({
      urgentContactName: 'করিম',
      urgentContactRelation: 'ভাই',
      urgentContactMobile: '+8801811111111',
      urgentContactAddress: 'ঢাকা',
    });
    const box = render().querySelector<HTMLInputElement>('input[type="checkbox"]')!;

    box.dispatchEvent(new Event('change'));
    expect(nominees.at(0).getRawValue().name).toBe('করিম');
    expect(nominees.at(0).disabled).toBe(true);

    box.dispatchEvent(new Event('change'));
    expect(nominees.at(0).enabled).toBe(true);
  });
});
