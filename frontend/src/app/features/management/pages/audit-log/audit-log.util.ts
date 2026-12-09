import type { AuditLogEntry } from '../../../../core/models/admin.model';

export interface DetailPair {
  readonly key: string;
  readonly value: string;
}

/** Client-side filters: the audit-log endpoint only supports limit/offset. */
export interface AuditFilters {
  readonly dateFrom: string;
  readonly dateTo: string;
  readonly action: string;
  readonly actor: string;
  readonly entityType: string;
  readonly search: string;
}

export const EMPTY_FILTERS: AuditFilters = {
  dateFrom: '',
  dateTo: '',
  action: '',
  actor: '',
  entityType: '',
  search: '',
};

const ACTION_VERBS = ['approve', 'reject', 'create', 'update', 'delete'];

/** Badge modifier for the action verb (approve/reject/create/update/delete). */
export function actionVerb(action: string): string {
  return action.split(/[._]/).find((part) => ACTION_VERBS.includes(part)) ?? '';
}

function inDateRange(createdAt: string, from: string, to: string): boolean {
  const created = new Date(createdAt).getTime();
  if (from && created < new Date(from).getTime()) return false;
  if (!to) return true;
  // End date is inclusive: allow the whole day.
  const end = new Date(to);
  end.setHours(23, 59, 59, 999);
  return created <= end.getTime();
}

function matchesSearch(entry: AuditLogEntry, term: string, actor: string): boolean {
  if (!term) return true;
  const haystack = [entry.action, entry.entityType, entry.entityId, entry.detail ?? '', actor]
    .join(' ')
    .toLowerCase();
  return haystack.includes(term);
}

export function filterEntries(
  entries: readonly AuditLogEntry[],
  f: AuditFilters,
  actorLabel: (id: string | null) => string,
): AuditLogEntry[] {
  const term = f.search.trim().toLowerCase();
  return entries.filter(
    (e) =>
      (!f.action || e.action === f.action) &&
      (!f.actor || e.actorAdminId === f.actor) &&
      (!f.entityType || e.entityType === f.entityType) &&
      inDateRange(e.createdAt, f.dateFrom, f.dateTo) &&
      matchesSearch(e, term, actorLabel(e.actorAdminId)),
  );
}

/** Parses the detail column as a JSON object into key/value pairs; other text is one unkeyed pair. */
export function parseDetail(detail: string | null): DetailPair[] {
  if (!detail) return [];
  try {
    const parsed: unknown = JSON.parse(detail);
    if (parsed !== null && typeof parsed === 'object' && !Array.isArray(parsed)) {
      return Object.entries(parsed as Record<string, unknown>).map(([key, value]) => ({
        key,
        value: typeof value === 'object' ? JSON.stringify(value) : String(value),
      }));
    }
    return [{ key: '', value: JSON.stringify(parsed) }];
  } catch {
    return [{ key: '', value: detail }];
  }
}
