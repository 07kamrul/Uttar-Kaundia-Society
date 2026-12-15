import { ChangeDetectorRef } from '@angular/core';
import { TestBed, type ComponentFixture } from '@angular/core/testing';
import { describe, expect, it, vi } from 'vitest';
import { MemberPickerComponent, type MemberPickerOption } from './member-picker.component';

const OPTIONS: MemberPickerOption[] = [
  { id: 1, fullName: 'Rahim Uddin', memberId: 'UK-001' },
  { id: 2, fullName: 'Karim Mia', memberId: null },
  { id: 3, fullName: 'Salma Begum' },
  { id: 4, fullName: 'Abul Kalam', memberId: 'UK-004' },
  { id: 5, fullName: 'Jamal Hossain', memberId: 'UK-005' },
  { id: 6, fullName: 'Nasima Akter', memberId: 'UK-006' },
  { id: 7, fullName: 'Rafiq Islam', memberId: 'UK-007' },
];

function setup(inputs: Record<string, unknown> = {}) {
  TestBed.configureTestingModule({ imports: [MemberPickerComponent] });
  const fixture = TestBed.createComponent(MemberPickerComponent);
  fixture.componentRef.setInput('options', OPTIONS);
  for (const [k, v] of Object.entries(inputs)) fixture.componentRef.setInput(k, v);
  fixture.detectChanges();
  const emitted: number[][] = [];
  fixture.componentInstance.selectionChange.subscribe((ids) => emitted.push(ids));
  return { fixture, cmp: fixture.componentInstance, el: fixture.nativeElement as HTMLElement, emitted };
}

function rerender(fixture: ComponentFixture<MemberPickerComponent>) {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

describe('MemberPickerComponent (coverage)', () => {
  it('shows the placeholder when nothing is selected', () => {
    const { el } = setup({ placeholder: 'Pick one' });
    expect(el.querySelector('.picker-placeholder')?.textContent).toContain('Pick one');
  });

  it('renders chips with remove buttons and an overflow count for >5 selections', () => {
    const { el } = setup({ selected: [1, 2, 3, 4, 5, 6] });
    expect(el.querySelectorAll('.picker-chip').length).toBe(6);
    expect(el.querySelectorAll('.picker-chip-remove').length).toBe(6);
    expect(el.querySelector('.picker-count')?.textContent).toContain('+1');
  });

  it('hides remove buttons and refuses to open when disabled', () => {
    const { el, cmp, fixture } = setup({ selected: [1], disabled: true });
    expect(el.querySelector('.picker-chip-remove')).toBeNull();
    (el.querySelector('.picker-control') as HTMLElement).click();
    rerender(fixture);
    expect(cmp.open()).toBe(false);
    expect(el.querySelector('.picker-dropdown')).toBeNull();
  });

  it('opens the dropdown, lists options with member ids and closes on backdrop', () => {
    const { el, cmp, fixture } = setup({ selected: [1] });
    cmp.query.set('stale');
    (el.querySelector('.picker-control') as HTMLElement).click();
    rerender(fixture);
    expect(cmp.query()).toBe('');
    expect(el.querySelectorAll('.picker-option').length).toBe(7);
    expect(el.querySelectorAll('.picker-option-id').length).toBe(5);
    expect(el.querySelector('.picker-option-selected .picker-option-check')?.textContent).toContain('✓');
    (el.querySelector('.picker-backdrop') as HTMLElement).click();
    rerender(fixture);
    expect(cmp.open()).toBe(false);
  });

  it('filters by name or member id and shows the empty text', async () => {
    const { el, cmp, fixture } = setup({ emptyText: 'none' });
    cmp.toggleOpen();
    rerender(fixture);
    const input = el.querySelector('.picker-search') as HTMLInputElement;
    input.click();
    input.value = 'uk-004';
    input.dispatchEvent(new Event('input'));
    rerender(fixture);
    expect(cmp.filteredOptions().map((o) => o.id)).toEqual([4]);
    cmp.query.set('karim');
    expect(cmp.filteredOptions().map((o) => o.id)).toEqual([2]);
    cmp.query.set('zzz');
    rerender(fixture);
    expect(el.querySelector('.picker-empty')?.textContent).toContain('none');
  });

  it('toggles options in multi mode and emits the new selection', () => {
    const { el, cmp, fixture, emitted } = setup({ selected: [1] });
    cmp.toggleOpen();
    rerender(fixture);
    const opts = el.querySelectorAll<HTMLButtonElement>('.picker-option');
    opts[1].click();
    opts[0].click();
    expect(emitted).toEqual([[1, 2], [2]]);
    expect(cmp.open()).toBe(true);
  });

  it('replaces the selection and closes in single mode', () => {
    const { cmp, emitted } = setup({ multiple: false, selected: [1] });
    cmp.toggleOpen();
    cmp.toggleOption(OPTIONS[2]);
    expect(emitted).toEqual([[3]]);
    expect(cmp.open()).toBe(false);
  });

  it('removes a chip without toggling the dropdown', () => {
    const { el, cmp, emitted } = setup({ selected: [1, 2] });
    (el.querySelector('.picker-chip-remove') as HTMLElement).click();
    expect(emitted).toEqual([[2]]);
    expect(cmp.open()).toBe(false);
  });

  it('toggles on Enter/Space only when the control itself is the target', () => {
    const { el, cmp } = setup({ selected: [1] });
    const control = el.querySelector('.picker-control') as HTMLElement;
    control.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', bubbles: true }));
    expect(cmp.open()).toBe(true);
    control.dispatchEvent(new KeyboardEvent('keydown', { key: ' ', bubbles: true }));
    expect(cmp.open()).toBe(false);
    const chip = el.querySelector('.picker-chip-remove') as HTMLElement;
    chip.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', bubbles: true }));
    expect(cmp.open()).toBe(false);
  });

  it('closes on Escape and stops propagation only when open', () => {
    const { cmp } = setup();
    const closed = { stopPropagation: vi.fn() } as unknown as Event;
    cmp.onEscape(closed);
    expect(closed.stopPropagation).not.toHaveBeenCalled();
    cmp.toggleOpen();
    const ev = { stopPropagation: vi.fn() } as unknown as Event;
    cmp.onEscape(ev);
    expect(ev.stopPropagation).toHaveBeenCalled();
    expect(cmp.open()).toBe(false);
  });
});
