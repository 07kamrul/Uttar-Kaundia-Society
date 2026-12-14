import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  computed,
  inject,
  signal,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormsModule } from '@angular/forms';
import { TranslatePipe, TranslateService } from '@ngx-translate/core';
import { type Observable, catchError, forkJoin, map, of, throwError } from 'rxjs';
import {
  type AdminUserDef,
  type PermissionDef,
  type PermissionOverride,
  RbacService,
  type RoleDef,
} from '../../../../core/services/rbac.service';
import { ConfirmModalComponent } from '../../../../shared/confirm-modal/confirm-modal.component';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { PasswordFieldComponent } from '../../../../shared/password-field/password-field.component';
import { BnNumberPipe } from '../../../../shared/pipes/bn-pipes';
import { SectionLoaderComponent } from '../../../../shared/section-loader/section-loader.component';
import {
  type OverrideChoice,
  type OverrideState,
  type PendingChange,
  type PermissionGroup,
  SUPER_ADMIN_ROLE,
  groupPermissions,
  overrideChanges,
  overrideChoice,
  overrideState,
  roleChanges,
  roleMemberCounts,
  withKeys,
  withOverrideChoice,
} from './role-permissions.util';

type RoleTab = 'roles' | 'overrides';

const ERR = 'admin.roleManagement.errors.';

/** Open on the first editable role; the locked super-admin role is read-only. */
function defaultRoleName(roles: readonly RoleDef[]): string {
  return (roles.find((role) => role.name !== SUPER_ADMIN_ROLE) ?? roles[0])?.name ?? '';
}

import { PageHeaderComponent } from '../../../../shared/page-header/page-header.component';
@Component({
  selector: 'app-role-management',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    PageHeaderComponent,
    FormsModule,
    TranslatePipe,
    PasswordFieldComponent,
    SectionLoaderComponent,
    ConfirmModalComponent,
    IconComponent,
    BnNumberPipe,
  ],
  templateUrl: './role-management.component.html',
  styleUrl: './role-management.component.scss',
})
export class RoleManagementComponent {
  private readonly rbac = inject(RbacService);
  private readonly translate = inject(TranslateService);
  private readonly destroyRef = inject(DestroyRef);

  readonly superAdminRole = SUPER_ADMIN_ROLE;
  readonly overrideOptions: readonly OverrideChoice[] = ['inherit', 'grant', 'revoke'];

  readonly permissions = signal<readonly PermissionDef[]>([]);
  readonly roles = signal<readonly RoleDef[]>([]);
  readonly users = signal<readonly AdminUserDef[]>([]);
  readonly loading = signal(true);
  readonly loadingUsers = signal(true);
  readonly usersFailed = signal(false);
  /** Blocking error key: the initial data could not be loaded. */
  readonly errorKey = signal<string | null>(null);
  /** Non-blocking error key from a save/refetch; keeps the page. */
  readonly actionErrorKey = signal<string | null>(null);
  readonly savedNotice = signal(false);

  readonly activeTab = signal<RoleTab>('roles');
  readonly selectedRoleName = signal('');
  readonly permissionSearch = signal('');
  readonly collapsedGroups = signal<ReadonlySet<string>>(new Set());

  /** Unsaved permission lists, per role id. */
  readonly roleDrafts = signal<Readonly<Record<number, readonly string[]>>>({});

  readonly selectedUserId = signal<number | null>(null);
  readonly savedOverrides = signal<readonly PermissionOverride[]>([]);
  readonly overrideDraft = signal<readonly PermissionOverride[] | null>(null);
  readonly loadingOverrides = signal(false);

  readonly confirmOpen = signal(false);
  readonly saving = signal(false);

  // Create administrator (unchanged behaviour, immediate save).
  newUserName = '';
  newUserEmail = '';
  newUserPassword = '';
  newUserRole = 'administrator';
  readonly creatingUser = signal(false);
  readonly createUserError = signal('');
  readonly createUserSuccess = signal('');

  roleAssignDraft = '';
  readonly savingRoleAssignment = signal(false);

  readonly selectedRole = computed(
    () => this.roles().find((role) => role.name === this.selectedRoleName()) ?? null,
  );
  readonly groups = computed(() => groupPermissions(this.permissions(), this.permissionSearch()));
  readonly allGroups = computed(() => groupPermissions(this.permissions(), ''));
  readonly memberCounts = computed(() =>
    this.usersFailed() ? null : roleMemberCounts(this.users()),
  );
  readonly selectedUser = computed(
    () => this.users().find((user) => user.id === this.selectedUserId()) ?? null,
  );
  readonly currentOverrides = computed(() => this.overrideDraft() ?? this.savedOverrides());
  readonly selectedUserRoleKeys = computed(() => {
    const user = this.selectedUser();
    return this.roles().find((role) => role.name === user?.role)?.permission_keys ?? [];
  });
  readonly overridesDirty = computed(() =>
    this.pendingChanges().some((change) => change.kind === 'override'),
  );
  readonly pendingChanges = computed<PendingChange[]>(() => {
    const drafts = this.roleDrafts();
    const roleLevel = this.roles().flatMap((role) =>
      drafts[role.id] ? roleChanges(role, drafts[role.id]) : [],
    );
    const user = this.selectedUser();
    const draft = this.overrideDraft();
    const userLevel = user && draft ? overrideChanges(user, this.savedOverrides(), draft) : [];
    return [...roleLevel, ...userLevel];
  });

  constructor() {
    this.load();
  }

  load(): void {
    this.loading.set(true);
    this.errorKey.set(null);
    this.actionErrorKey.set(null);
    forkJoin({
      permissions: this.tagged(this.rbac.listPermissions(), 'loadPermissionsFailed'),
      roles: this.tagged(this.rbac.listRoles(), 'loadRolesFailed'),
    })
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: ({ permissions, roles }) => {
          this.permissions.set(permissions);
          this.roles.set(roles);
          this.roleDrafts.set({});
          this.selectedRoleName.set(this.selectedRoleName() || defaultRoleName(roles));
          this.loading.set(false);
        },
        error: (err: unknown) => {
          this.errorKey.set(
            typeof err === 'object' &&
              err !== null &&
              'key' in err &&
              typeof (err as { key?: unknown }).key === 'string'
              ? (err as { key: string }).key
              : `${ERR}loadPermissionsFailed`,
          );
          this.loading.set(false);
        },
      });
    this.loadUsers();
  }

  /** Maps a load failure to its i18n key so forkJoin reports which call failed. */
  private tagged<T>(source: Observable<T>, key: string): Observable<T> {
    return source.pipe(catchError(() => throwError(() => ({ key: `${ERR}${key}` }))));
  }

  private loadUsers(): void {
    this.loadingUsers.set(true);
    this.rbac
      .listUsers()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (users) => {
          this.users.set(users);
          this.usersFailed.set(false);
          this.loadingUsers.set(false);
          if (users[0] && this.selectedUserId() === null) this.selectUser(users[0].id);
        },
        error: () => {
          this.usersFailed.set(true);
          this.actionErrorKey.set(`${ERR}loadUsersFailed`);
          this.loadingUsers.set(false);
        },
      });
  }

  // --- Roles tab ---------------------------------------------------------

  selectRole(name: string): void {
    this.selectedRoleName.set(name);
    this.permissionSearch.set('');
  }

  roleLabel(name: string): string {
    const key = `admin.roleManagement.roles.${name}`;
    const label = this.translate.instant(key);
    return label === key ? name : label;
  }

  isLocked(role: RoleDef): boolean {
    return role.name === SUPER_ADMIN_ROLE;
  }

  roleKeys(role: RoleDef): readonly string[] {
    return this.roleDrafts()[role.id] ?? role.permission_keys;
  }

  hasPermission(role: RoleDef, key: string): boolean {
    return this.isLocked(role) || this.roleKeys(role).includes(key);
  }

  enabledCount(role: RoleDef): number {
    return this.isLocked(role) ? this.permissions().length : this.roleKeys(role).length;
  }

  isGroupAllOn(role: RoleDef, group: PermissionGroup): boolean {
    return group.permissions.every((p) => this.hasPermission(role, p.key));
  }

  isCollapsed(categoryKey: string): boolean {
    return this.collapsedGroups().has(categoryKey);
  }

  toggleCollapsed(categoryKey: string): void {
    this.collapsedGroups.update((set) => {
      const next = new Set(set);
      if (next.has(categoryKey)) next.delete(categoryKey);
      else next.add(categoryKey);
      return next;
    });
  }

  togglePermission(role: RoleDef, key: string): void {
    this.setKeys(role, [key], !this.hasPermission(role, key));
  }

  setGroup(role: RoleDef, group: PermissionGroup, enable: boolean): void {
    this.setKeys(
      role,
      group.permissions.map((p) => p.key),
      enable,
    );
  }

  private setKeys(role: RoleDef, keys: readonly string[], enable: boolean): void {
    if (this.isLocked(role) || this.saving()) return;
    const next = withKeys(this.roleKeys(role), keys, enable);
    this.savedNotice.set(false);
    this.roleDrafts.update((drafts) => ({ ...drafts, [role.id]: next }));
  }

  // --- Overrides tab -----------------------------------------------------

  selectUser(userId: number | string | null): void {
    if (this.overridesDirty()) return;
    const id = userId === null || userId === '' ? null : Number(userId);
    this.selectedUserId.set(id);
    this.overrideDraft.set(null);
    this.roleAssignDraft = this.selectedUser()?.role ?? '';
    if (id !== null) this.loadOverrides(id);
  }

  private loadOverrides(userId: number): void {
    this.loadingOverrides.set(true);
    this.savedOverrides.set([]);
    this.rbac
      .listUserOverrides(userId)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (overrides) => {
          this.savedOverrides.set(overrides);
          this.loadingOverrides.set(false);
        },
        error: () => {
          this.actionErrorKey.set(`${ERR}loadOverridesFailed`);
          this.loadingOverrides.set(false);
        },
      });
  }

  overrideStateOf(key: string): OverrideState {
    return overrideState(this.selectedUserRoleKeys(), this.currentOverrides(), key);
  }

  overrideChoiceOf(key: string): OverrideChoice {
    return overrideChoice(this.currentOverrides(), key);
  }

  setOverrideChoice(key: string, choice: OverrideChoice): void {
    if (this.saving()) return;
    this.savedNotice.set(false);
    this.overrideDraft.set(withOverrideChoice(this.currentOverrides(), key, choice));
  }

  permissionLabel(key: string): string {
    return this.permissions().find((p) => p.key === key)?.description ?? key;
  }

  // --- Unsaved changes ---------------------------------------------------

  discard(): void {
    this.roleDrafts.set({});
    this.overrideDraft.set(null);
    this.confirmOpen.set(false);
  }

  requestSave(): void {
    if (this.pendingChanges().length) this.confirmOpen.set(true);
  }

  confirmSave(): void {
    const requests = [...this.roleSaveRequests(), ...this.overrideSaveRequests()];
    if (!requests.length) return;
    this.saving.set(true);
    this.actionErrorKey.set(null);
    forkJoin(requests)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe((results) => {
        const failed = results.some((ok) => !ok);
        this.saving.set(false);
        this.confirmOpen.set(false);
        this.savedNotice.set(!failed);
        if (failed) this.actionErrorKey.set(`${ERR}saveChangeFailed`);
      });
  }

  /** One request per changed role; each applies its own result and never errors. */
  private roleSaveRequests(): Observable<boolean>[] {
    const drafts = this.roleDrafts();
    return this.roles()
      .filter((role) => drafts[role.id] && roleChanges(role, drafts[role.id]).length)
      .map((role) =>
        this.rbac.updateRolePermissions(role.id, [...drafts[role.id]]).pipe(
          map((updated) => {
            this.roles.update((roles) =>
              roles.map((r) =>
                r.id === role.id ? { ...r, permission_keys: updated.permission_keys } : r,
              ),
            );
            this.roleDrafts.update((drafts) =>
              Object.fromEntries(Object.entries(drafts).filter(([id]) => Number(id) !== role.id)),
            );
            return true;
          }),
          catchError(() => of(false)),
        ),
      );
  }

  private overrideSaveRequests(): Observable<boolean>[] {
    const userId = this.selectedUserId();
    const draft = this.overrideDraft();
    if (userId === null || !draft || !this.overridesDirty()) return [];
    return [
      this.rbac.setUserOverrides(userId, [...draft]).pipe(
        map((saved) => {
          this.savedOverrides.set(saved);
          this.overrideDraft.set(null);
          return true;
        }),
        catchError(() => of(false)),
      ),
    ];
  }

  changeRoleLabel(change: PendingChange): string {
    return change.kind === 'role' ? this.roleLabel(change.roleName) : change.userName;
  }

  changeValueKey(change: PendingChange): string {
    if (change.kind === 'role') {
      return `admin.roleManagement.confirm.${change.enabled ? 'enabled' : 'disabled'}`;
    }
    return `admin.roleManagement.override.options.${change.choice}`;
  }

  // --- Admin accounts (existing, immediate) --------------------------------

  createUser(): void {
    if (!this.newUserName || !this.newUserEmail || !this.newUserPassword || !this.newUserRole)
      return;
    this.creatingUser.set(true);
    this.createUserError.set('');
    this.createUserSuccess.set('');
    this.rbac
      .createUser({
        name: this.newUserName,
        email: this.newUserEmail,
        password: this.newUserPassword,
        role: this.newUserRole,
        role_id: null,
      })
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (user) => {
          this.users.update((users) => [...users, user]);
          this.createUserSuccess.set(
            `${this.translate.instant('admin.roleManagement.createAdmin.successPrefix')} ${user.email}`,
          );
          this.newUserName = '';
          this.newUserEmail = '';
          this.newUserPassword = '';
          this.creatingUser.set(false);
        },
        error: (err: unknown) => {
          const detail = (err as { error?: { detail?: unknown } } | null)?.error?.detail;
          this.createUserError.set(
            typeof detail === 'string' ? detail : this.translate.instant(`${ERR}createUserFailed`),
          );
          this.creatingUser.set(false);
        },
      });
  }

  assignRole(): void {
    const userId = this.selectedUserId();
    if (!userId || !this.roleAssignDraft) return;
    this.savingRoleAssignment.set(true);
    this.rbac
      .updateUserRole(userId, this.roleAssignDraft, null)
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (updated) => {
          this.users.update((users) => users.map((u) => (u.id === updated.id ? updated : u)));
          this.savingRoleAssignment.set(false);
        },
        error: () => {
          this.actionErrorKey.set(`${ERR}assignRoleFailed`);
          this.savingRoleAssignment.set(false);
        },
      });
  }
}
