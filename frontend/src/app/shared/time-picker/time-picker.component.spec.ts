import { ComponentFixture, TestBed } from '@angular/core/testing';
import { describe, expect, it, vi } from 'vitest';
import { TimePickerComponent } from './time-picker.component';

describe('TimePickerComponent', () => {
  function create(): ComponentFixture<TimePickerComponent> {
    TestBed.configureTestingModule({});
    const fixture = TestBed.createComponent(TimePickerComponent);
    fixture.detectChanges();
    return fixture;
  }

  it('emits the raw native value on change and "" on clear', () => {
    const fixture = create();
    const emitted: string[] = [];
    fixture.componentInstance.valueChange.subscribe((v: string) => emitted.push(v));
    fixture.componentInstance.onNativeChange({ target: { value: '09:05' } } as never);
    expect(emitted).toEqual(['09:05']);
    fixture.componentInstance.clear({ stopPropagation: () => {} } as never);
    expect(emitted).toEqual(['09:05', '']);
  });

  it('blocks manual typing but allows Tab/Escape/Shift', () => {
    const fixture = create();
    const prevented: string[] = [];
    const key = (k: string) => ({ key: k, preventDefault: () => prevented.push(k) });
    fixture.componentInstance.onKeydown(key('Tab') as never);
    fixture.componentInstance.onKeydown(key('Escape') as never);
    fixture.componentInstance.onKeydown(key('Shift') as never);
    fixture.componentInstance.onKeydown(key('a') as never);
    fixture.componentInstance.onKeydown(key('5') as never);
    expect(prevented).toEqual(['a', '5']);
  });

  it('opens the native picker when supported, falls back to focus otherwise', () => {
    const fixture = create();
    const focus = vi.fn();
    const showPicker = vi.fn();
    fixture.componentInstance.nativeInput = { nativeElement: { focus, showPicker } } as never;

    fixture.componentInstance.openPicker();
    expect(showPicker).toHaveBeenCalled();

    // showPicker throwing falls back to focus.
    showPicker.mockImplementation(() => {
      throw new Error('not allowed');
    });
    fixture.componentInstance.openPicker();
    expect(focus).toHaveBeenCalled();

    // No native input at all is a no-op.
    fixture.componentInstance.nativeInput = undefined;
    fixture.componentInstance.openPicker();
    expect(focus).toHaveBeenCalledTimes(1);

    // Disabled inputs never open.
    fixture.componentInstance.disabled = true;
    fixture.componentInstance.nativeInput = { nativeElement: { focus, showPicker } } as never;
    fixture.componentInstance.openPicker();
    expect(focus).toHaveBeenCalledTimes(1);
    expect(showPicker).toHaveBeenCalledTimes(2);
  });

  it('renders a native time input wired to onNativeChange', () => {
    const fixture = create();
    const input = fixture.nativeElement.querySelector('input[type="time"]') as HTMLInputElement;
    expect(input).not.toBeNull();
    input.value = '15:30';
    input.dispatchEvent(new Event('change'));
    const emitted: string[] = [];
    fixture.componentInstance.valueChange.subscribe((v: string) => emitted.push(v));
    input.dispatchEvent(new Event('change'));
    expect(emitted).toEqual(['15:30']);
  });
});
