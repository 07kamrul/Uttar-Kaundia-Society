import type {
  AdminUserDef,
  PermissionDef,
  PermissionOverride,
  RoleDef,
} from '../../../../core/services/rbac.service';

export const SUPER_ADMIN_ROLE = 'super_admin';

export interface PermissionGroup {
  readonly categoryKey: string;
  readonly permissions: readonly PermissionDef[];
}

/** What a single admin effectively gets for one permission. */
export type OverrideState = 'role' | 'grant' | 'revoke' | 'none';

/** The choice an editor makes per permission on the overrides tab. */
export type OverrideChoice = 'inherit' | 'grant' | 'revoke';

export type PendingChange =
  | {
      readonly kind: 'role';
      readonly roleId: number;
      readonly roleName: string;
      readonly key: string;
      readonly enabled: boolean;
    }
  | {
      readonly kind: 'override';
      readonly userId: number;
      readonly userName: string;
      readonly key: string;
      readonly choice: OverrideChoice;
    };

// Resources grouped into reviewer-friendly categories; anything not listed
// lands in "other" so a new backend permission still renders.
const CATEGORY_RESOURCES: readonly { key: string; resources: readonly string[] }[] = [
  { key: 'access', resources: ['user', 'role', 'system', 'organization', 'audit'] },
  { key: 'members', resources: ['member', 'membership', 'document'] },
  { key: 'properties', resources: ['property', 'boundary', 'neighbour'] },
  { key: 'feesFinance', resources: ['fee_settings', 'cost', 'finance'] },
  { key: 'complaints', resources: ['complaint', 'request'] },
  { key: 'content', resources: ['notice', 'event', 'resolution_book', 'roadmap'] },
  { key: 'reports', resources: ['report'] },
  { key: 'selfService', resources: ['profile'] },
];

function matchesSearch(permission: PermissionDef, search: string): boolean {
  return (
    !search ||
    permission.description.toLowerCase().includes(search) ||
    permission.key.toLowerCase().includes(search)
  );
}

export function groupPermissions(
  permissions: readonly PermissionDef[],
  rawSearch: string,
): PermissionGroup[] {
  const search = rawSearch.trim().toLowerCase();
  const visible = permissions.filter((p) => matchesSearch(p, search));
  const grouped = CATEGORY_RESOURCES.map((category) => ({
    categoryKey: category.key,
    permissions: visible.filter((p) => category.resources.includes(p.resource)),
  })).filter((group) => group.permissions.length > 0);
  const known = new Set(CATEGORY_RESOURCES.flatMap((c) => c.resources));
  const other = visible.filter((p) => !known.has(p.resource));
  return other.length ? [...grouped, { categoryKey: 'other', permissions: other }] : grouped;
}

/** New key list with `keys` switched on or off; never mutates the input. */
export function withKeys(
  current: readonly string[],
  keys: readonly string[],
  enable: boolean,
): string[] {
  return enable
    ? [...new Set([...current, ...keys])]
    : current.filter((key) => !keys.includes(key));
}

export function roleChanges(role: RoleDef, draft: readonly string[]): PendingChange[] {
  const before = new Set(role.permission_keys);
  const after = new Set(draft);
  const added = draft.filter((key) => !before.has(key));
  const removed = role.permission_keys.filter((key) => !after.has(key));
  return [
    ...added.map((key) => ({ key, enabled: true })),
    ...removed.map((key) => ({ key, enabled: false })),
  ].map(({ key, enabled }) => ({
    kind: 'role' as const,
    roleId: role.id,
    roleName: role.name,
    key,
    enabled,
  }));
}

export function overrideChoice(
  overrides: readonly PermissionOverride[],
  key: string,
): OverrideChoice {
  const found = overrides.find((o) => o.permission_key === key);
  if (!found) return 'inherit';
  return found.granted ? 'grant' : 'revoke';
}

export function withOverrideChoice(
  overrides: readonly PermissionOverride[],
  key: string,
  choice: OverrideChoice,
): PermissionOverride[] {
  const rest = overrides.filter((o) => o.permission_key !== key);
  return choice === 'inherit'
    ? rest
    : [...rest, { permission_key: key, granted: choice === 'grant' }];
}

export function overrideChanges(
  user: AdminUserDef,
  saved: readonly PermissionOverride[],
  draft: readonly PermissionOverride[],
): PendingChange[] {
  const keys = [...new Set([...saved, ...draft].map((o) => o.permission_key))];
  return keys
    .filter((key) => overrideChoice(saved, key) !== overrideChoice(draft, key))
    .map((key) => ({
      kind: 'override' as const,
      userId: user.id,
      userName: user.name,
      key,
      choice: overrideChoice(draft, key),
    }));
}

/** Effective state of one permission for one admin: role default plus override. */
export function overrideState(
  roleKeys: readonly string[],
  overrides: readonly PermissionOverride[],
  key: string,
): OverrideState {
  const choice = overrideChoice(overrides, key);
  if (choice !== 'inherit') return choice;
  return roleKeys.includes(key) ? 'role' : 'none';
}

/** Admins per role name, from the admin user list. */
export function roleMemberCounts(users: readonly AdminUserDef[]): ReadonlyMap<string, number> {
  return users.reduce(
    (counts, user) => new Map(counts).set(user.role, (counts.get(user.role) ?? 0) + 1),
    new Map<string, number>(),
  );
}
