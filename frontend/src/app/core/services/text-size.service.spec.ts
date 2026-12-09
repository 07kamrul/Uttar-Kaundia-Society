import { TestBed } from '@angular/core/testing';
import { afterEach, describe, expect, it } from 'vitest';
import { TEXT_SIZE_KEY, TextSizeService } from './text-size.service';

class MemoryStorage {
  private readonly entries = new Map<string, string>();
  getItem(key: string): string | null {
    return this.entries.get(key) ?? null;
  }
  setItem(key: string, value: string): void {
    this.entries.set(key, String(value));
  }
}

function create(stored: string | null): TextSizeService {
  const storage = new MemoryStorage();
  if (stored !== null) storage.setItem(TEXT_SIZE_KEY, stored);
  Object.defineProperty(globalThis, 'localStorage', {
    value: storage,
    configurable: true,
    writable: true,
  });
  document.documentElement.classList.remove('text-lg', 'text-sm');
  TestBed.configureTestingModule({});
  return TestBed.inject(TextSizeService);
}

afterEach(() => {
  document.documentElement.classList.remove('text-lg', 'text-sm');
});

const hasClass = (name: string) => document.documentElement.classList.contains(name);

describe('TextSizeService', () => {
  it('is off by default and leaves the html class alone', () => {
    const service = create(null);
    expect(service.large()).toBe(false);
    expect(document.documentElement.classList.contains('text-lg')).toBe(false);
  });

  it('restores the stored large setting and applies html.text-lg', () => {
    const service = create('lg');
    expect(service.large()).toBe(true);
    expect(document.documentElement.classList.contains('text-lg')).toBe(true);
  });

  it('toggle switches the class and persists it', () => {
    const service = create(null);
    service.toggle();
    expect(service.large()).toBe(true);
    expect(document.documentElement.classList.contains('text-lg')).toBe(true);
    expect(globalThis.localStorage.getItem(TEXT_SIZE_KEY)).toBe('lg');
    service.toggle();
    expect(service.large()).toBe(false);
    expect(document.documentElement.classList.contains('text-lg')).toBe(false);
    expect(globalThis.localStorage.getItem(TEXT_SIZE_KEY)).toBe('0');
  });

  it('defaults to the medium size with neither class applied', () => {
    const service = create(null);
    expect(service.size()).toBe('md');
    expect(hasClass('text-sm')).toBe(false);
    expect(hasClass('text-lg')).toBe(false);
  });

  it('restores a stored small size and applies html.text-sm', () => {
    const service = create('sm');
    expect(service.size()).toBe('sm');
    expect(service.large()).toBe(false);
    expect(hasClass('text-sm')).toBe(true);
  });

  it('setSize switches between the three sizes, keeping one class at a time, and persists it', () => {
    const service = create(null);
    service.setSize('sm');
    expect(hasClass('text-sm')).toBe(true);
    expect(hasClass('text-lg')).toBe(false);
    expect(globalThis.localStorage.getItem(TEXT_SIZE_KEY)).toBe('sm');
    service.setSize('lg');
    expect(service.large()).toBe(true);
    expect(hasClass('text-sm')).toBe(false);
    expect(hasClass('text-lg')).toBe(true);
    expect(globalThis.localStorage.getItem(TEXT_SIZE_KEY)).toBe('lg');
    service.setSize('md');
    expect(hasClass('text-sm')).toBe(false);
    expect(hasClass('text-lg')).toBe(false);
    expect(globalThis.localStorage.getItem(TEXT_SIZE_KEY)).toBe('0');
  });

  it('treats an unknown stored value as medium', () => {
    expect(create('huge').size()).toBe('md');
  });

  it('toggle from small goes to large', () => {
    const service = create('sm');
    service.toggle();
    expect(service.size()).toBe('lg');
  });
});
