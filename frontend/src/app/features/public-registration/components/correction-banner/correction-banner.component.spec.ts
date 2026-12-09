import { TestBed } from '@angular/core/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { beforeEach, describe, expect, it } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import type { CorrectionContext } from '../../registration-page.component';
import { CorrectionBannerComponent } from './correction-banner.component';

function render(context: CorrectionContext) {
  const fixture = TestBed.createComponent(CorrectionBannerComponent);
  fixture.componentRef.setInput('context', context);
  fixture.detectChanges();
  return { fixture, el: fixture.nativeElement as HTMLElement };
}

const CTX: CorrectionContext = {
  reason: 'ছবি অস্পষ্ট',
  fieldLabelKeys: ['application.fields.photo', 'application.fields.nid'],
  steps: [1],
  round: 2,
};

describe('CorrectionBannerComponent', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [CorrectionBannerComponent],
      providers: [provideTranslateService()],
    }).compileComponents();
    const t = TestBed.inject(TranslateService);
    t.setTranslation('bn', bn);
    t.use('bn');
  });

  it('renders an accessible note labelled by the round title', () => {
    const { el } = render(CTX);
    const note = el.querySelector('aside[role="note"]') as HTMLElement;
    expect(note.getAttribute('aria-labelledby')).toBe('cb-title');
    const title = el.querySelector('#cb-title') as HTMLElement;
    expect(title.textContent).toContain('সংশোধন ধাপ 2');
  });

  it('shows the rejection reason when present', () => {
    const { el } = render(CTX);
    const reason = el.querySelector('.cb-reason') as HTMLElement;
    expect(reason.textContent).toContain('ছবি অস্পষ্ট');
  });

  it('hides the reason block when the reason is null or empty', () => {
    expect(render({ ...CTX, reason: null }).el.querySelector('.cb-reason')).toBeNull();
  });

  it('lists a translated label per flagged field', () => {
    const { el } = render(CTX);
    const items = [...el.querySelectorAll('.cb-fields li')].map((li) => li.textContent?.trim());
    expect(items).toHaveLength(2);
    expect(items).not.toContain('application.fields.photo');
    expect(el.querySelector('.cb-sub')?.textContent).toContain('যা সংশোধন করতে হবে');
  });

  it('omits the field list and its heading when nothing is flagged', () => {
    const { el } = render({ ...CTX, fieldLabelKeys: [] });
    expect(el.querySelector('.cb-fields')).toBeNull();
    expect(el.querySelector('.cb-sub')).toBeNull();
  });

  it('always shows the step hint', () => {
    const { el } = render({ reason: null, fieldLabelKeys: [], steps: [], round: 1 });
    expect(el.querySelector('.cb-hint')?.textContent).toContain('পুনরায় জমা দিন');
  });

  it('updates when the context input changes', () => {
    const { fixture, el } = render(CTX);
    fixture.componentRef.setInput('context', { ...CTX, reason: 'নতুন কারণ', round: 3 });
    fixture.detectChanges();
    expect(el.querySelector('.cb-reason')?.textContent).toContain('নতুন কারণ');
    expect(el.querySelector('#cb-title')?.textContent).toContain('সংশোধন ধাপ 3');
  });

  it('renders multi-line reasons as text, not HTML', () => {
    const { el } = render({ ...CTX, reason: '<b>x</b>' });
    expect(el.querySelector('.cb-reason b')).toBeNull();
    expect(el.querySelector('.cb-reason')?.textContent).toContain('<b>x</b>');
  });
});
