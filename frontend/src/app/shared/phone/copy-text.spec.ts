import { afterEach, describe, expect, it, vi } from 'vitest';
import { copyText } from './copy-text';

function setClipboard(value: unknown): void {
  Object.defineProperty(navigator, 'clipboard', { value, configurable: true });
}

afterEach(() => {
  setClipboard(undefined);
  document.body.textContent = '';
  vi.restoreAllMocks();
});

describe('copyText', () => {
  it('uses navigator.clipboard.writeText when available', async () => {
    const writeText = vi.fn().mockResolvedValue(undefined);
    setClipboard({ writeText });
    const execCommand = vi.fn();
    document.execCommand = execCommand as unknown as typeof document.execCommand;

    await copyText('hello');

    expect(writeText).toHaveBeenCalledWith('hello');
    expect(execCommand).not.toHaveBeenCalled();
    expect(document.querySelector('textarea')).toBeNull();
  });

  it('propagates a clipboard.writeText rejection', async () => {
    setClipboard({ writeText: vi.fn().mockRejectedValue(new Error('denied')) });

    await expect(copyText('hello')).rejects.toThrow('denied');
    // The fallback must not run for an async-clipboard failure.
    expect(document.querySelectorAll('textarea').length).toBe(0);
  });

  it('falls back to a textarea + execCommand when the Clipboard API is missing', async () => {
    setClipboard(undefined);
    const execCommand = vi.fn(() => true);
    document.execCommand = execCommand as unknown as typeof document.execCommand;
    const areas: HTMLTextAreaElement[] = [];
    const originalCreate = document.createElement.bind(document);
    vi.spyOn(document, 'createElement').mockImplementation((tag: string) => {
      const el = originalCreate(tag);
      if (tag === 'textarea') areas.push(el as HTMLTextAreaElement);
      return el;
    });

    await expect(copyText('fallback text')).resolves.toBeUndefined();

    expect(execCommand).toHaveBeenCalledWith('copy');
    expect(areas.length).toBe(1);
    expect(areas[0].value).toBe('fallback text');
    expect(areas[0].getAttribute('readonly')).toBe('');
    expect(document.querySelectorAll('textarea').length).toBe(0);
  });

  it('rejects when execCommand returns false', async () => {
    setClipboard(undefined);
    document.execCommand = vi.fn(() => false) as unknown as typeof document.execCommand;

    await expect(copyText('nope')).rejects.toThrow('copy command was refused');
    expect(document.querySelectorAll('textarea').length).toBe(0);
  });

  it('removes the textarea from the DOM even when the copy fails', async () => {
    setClipboard(undefined);
    document.execCommand = vi.fn(() => false) as unknown as typeof document.execCommand;

    await copyText('cleanup check').catch(() => undefined);

    expect(document.body.querySelector('textarea')).toBeNull();
  });
});
