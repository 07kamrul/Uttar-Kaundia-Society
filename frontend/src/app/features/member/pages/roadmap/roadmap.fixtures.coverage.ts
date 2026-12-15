import type {
  Roadmap,
  RoadmapItem,
  RoadmapStatus,
  RoadmapTimeframe,
} from '../../../../core/services/roadmap.service';

export function roadmapItem(id: number, status: RoadmapStatus, text = `Item ${id}`): RoadmapItem {
  return {
    id,
    timeframeId: 1,
    text,
    status,
    targetDate: null,
    owner: null,
    note: id % 2 ? 'a note' : null,
    sortOrder: id,
    completedAt: status === 'done' ? '2026-03-01T00:00:00Z' : null,
    updatedAt: null,
  };
}

export function timeframe(id: number, items: RoadmapItem[], percent = 50): RoadmapTimeframe {
  return {
    id,
    key: `tf${id}`,
    nameBn: `সময় ${id}`,
    nameEn: `Phase ${id}`,
    windowBn: '০-৬ মাস',
    windowEn: '0-6 months',
    sortOrder: id,
    items,
    total: items.length,
    done: items.filter((i) => i.status === 'done').length,
    inProgress: items.filter((i) => i.status === 'in_progress').length,
    planned: items.filter((i) => i.status === 'planned').length,
    percent,
  };
}

export function roadmapFixture(): Roadmap {
  const many = Array.from({ length: 8 }, (_, i) =>
    roadmapItem(10 + i, (['done', 'in_progress', 'planned'] as const)[i % 3]),
  );
  return {
    lastUpdated: '2026-03-02T00:00:00Z',
    totals: { total: 10, done: 3, inProgress: 3, planned: 4, percent: 30 },
    timeframes: [
      timeframe(1, many, 40),
      timeframe(2, [roadmapItem(1, 'done'), roadmapItem(2, 'planned')], 0),
      timeframe(3, [], 0),
    ],
  };
}
