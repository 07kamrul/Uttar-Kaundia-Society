import { afterEach, describe, expect, it, vi } from 'vitest';
import { copyText } from './copy-text';

describe('copyText', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    Reflect.deleteProperty(navigator, 'clipboard');
  });

  it('uses the async Clipboard API when available', async () => {
    const writeText = vi.fn().mockResolvedValue(undefined);
    Object.defineProperty(navigator, 'clipboard', {
      value: { writeText },
      configurable: true,
    });
    const appendChild = vi.spyOn(document.body, 'appendChild');

    await expect(copyText('01711000000')).resolves.toBeUndefined();
    expect(writeText).toHaveBeenCalledWith('01711000000');
    // No textarea fallback needed.
    expect(appendChild).not.toHaveBeenCalled();
  });

  it('falls back to a hidden textarea + execCommand when the Clipboard API is missing', async () => {
    Object.defineProperty(navigator, 'clipboard', { value: undefined, configurable: true });
    const execCommand = vi.fn(() => true);
    document.execCommand = execCommand as unknown as typeof document.execCommand;
    const appended: HTMLTextAreaElement[] = [];
    const originalAppend = document.body.appendChild.bind(document.body);
    const originalRemove = document.body.removeChild.bind(document.body);
    vi.spyOn(document.body, 'appendChild').mockImplementation(((el: HTMLElement) => {
      appended.push(el as HTMLTextAreaElement);
      return originalAppend(el);
    }) as never);
    const removeSpy = vi.spyOn(document.body, 'removeChild');

    await expect(copyText('hello')).resolves.toBeUndefined();
    expect(execCommand).toHaveBeenCalledWith('copy');
    expect(appended).toHaveLength(1);
    expect(appended[0].value).toBe('hello');
    expect(appended[0].getAttribute('readonly')).toBe('');
    expect(removeSpy).toHaveBeenCalled();
  });

  it('rejects when execCommand refuses, and still removes the textarea', async () => {
    Object.defineProperty(navigator, 'clipboard', { value: undefined, configurable: true });
    document.execCommand = vi.fn(() => false) as unknown as typeof document.execCommand;
    const removeSpy = vi.spyOn(document.body, 'removeChild');

    await expect(copyText('x')).rejects.toThrow('copy command was refused');
    expect(removeSpy).toHaveBeenCalled();
  });
});
