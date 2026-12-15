import { afterEach, vi } from 'vitest';
import { renderRoadmapShareImage } from './roadmap-share-image';
import { roadmapFixture, roadmapItem, timeframe } from './roadmap.fixtures.coverage';

interface Recorder {
  texts: string[];
}

function stubContext(rec: Recorder): CanvasRenderingContext2D {
  return new Proxy(
    {},
    {
      get: (_t, prop) => {
        if (prop === 'measureText') return (text: string) => ({ width: String(text).length * 12 });
        if (prop === 'fillText') return (text: string) => rec.texts.push(text);
        return () => undefined;
      },
      set: () => true,
    },
  ) as unknown as CanvasRenderingContext2D;
}

function stubCanvas(opts: { noContext?: boolean; blob?: Blob | null } = {}): Recorder {
  const rec: Recorder = { texts: [] };
  const realCreate = document.createElement.bind(document);
  vi.spyOn(document, 'createElement').mockImplementation((tag: string) => {
    if (tag !== 'canvas') return realCreate(tag);
    return {
      width: 0,
      height: 0,
      getContext: () => (opts.noContext ? null : stubContext(rec)),
      toBlob: (cb: (b: Blob | null) => void) =>
        cb(opts.blob === undefined ? new Blob(['png'], { type: 'image/png' }) : opts.blob),
    } as unknown as HTMLCanvasElement;
  });
  return rec;
}

afterEach(() => vi.restoreAllMocks());

describe('renderRoadmapShareImage', () => {
  it('draws the Bangla header, columns, markers and returns a PNG blob', async () => {
    // Arrange
    const rec = stubCanvas();

    // Act
    const blob = await renderRoadmapShareImage(roadmapFixture(), 'bn');

    // Assert
    expect(blob.type).toBe('image/png');
    expect(rec.texts).toContain('আমাদের পরিকল্পনা');
    expect(rec.texts.some((t) => t.startsWith('সর্বশেষ আপডেট'))).toBe(true);
    expect(rec.texts).toContain('Item 10');
  });

  it('uses English labels for any non-Bangla language and skips a missing update date', async () => {
    const rec = stubCanvas();
    const roadmap = { ...roadmapFixture(), lastUpdated: null };

    await renderRoadmapShareImage(roadmap, 'fr');

    expect(rec.texts).toContain('Our Roadmap');
    expect(rec.texts.some((t) => t.startsWith('Last updated'))).toBe(false);
  });

  it('clamps long items to two lines with an ellipsis and summarises overflow as "+ N more"', async () => {
    const rec = stubCanvas();
    const longText = Array.from({ length: 80 }, (_, i) => `word${i}`).join(' ');
    const items = Array.from({ length: 12 }, (_, i) => roadmapItem(100 + i, 'planned', longText));
    const roadmap = { ...roadmapFixture(), timeframes: [timeframe(1, items, 10)] };

    await renderRoadmapShareImage(roadmap, 'en');

    expect(rec.texts.some((t) => t.endsWith('…'))).toBe(true);
    expect(rec.texts.some((t) => /^\+ \d+ more$/.test(t))).toBe(true);
  });

  it('handles a roadmap with no timeframes', async () => {
    stubCanvas();
    const blob = await renderRoadmapShareImage({ ...roadmapFixture(), timeframes: [] }, 'en');
    expect(blob).toBeInstanceOf(Blob);
  });

  it('rejects when the canvas has no 2D context', async () => {
    stubCanvas({ noContext: true });
    await expect(renderRoadmapShareImage(roadmapFixture(), 'bn')).rejects.toThrow(
      'Canvas 2D context unavailable',
    );
  });

  it('rejects when PNG encoding fails', async () => {
    stubCanvas({ blob: null });
    await expect(renderRoadmapShareImage(roadmapFixture(), 'bn')).rejects.toThrow(
      'PNG encoding failed',
    );
  });
});
