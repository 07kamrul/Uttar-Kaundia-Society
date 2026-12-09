import { TestBed } from '@angular/core/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import {
  RbacService,
  type AdminUserDef,
  type PermissionDef,
  type PermissionOverride,
  type RoleDef,
} from '../../../../core/services/rbac.service';
import { RoleManagementComponent } from './role-management.component';
import { overrideState, roleChanges, withKeys, withOverrideChoice } from './role-permissions.util';

const PERMS: PermissionDef[] = [
  { key: 'member.manage', resource: 'member', action: 'manage', description: 'Manage members' },
  { key: 'membership.review', resource: 'membership', action: 'review', description: 'Review' },
  { key: 'finance.manage', resource: 'finance', action: 'manage', description: 'Finance' },
];

const ROLES: RoleDef[] = [
  { id: 1, name: 'super_admin', description: null, permission_keys: PERMS.map((p) => p.key) },
  { id: 2, name: 'executive_committee', description: null, permission_keys: ['member.manage'] },
];

const USERS: AdminUserDef[] = [
  { id: 10, name: 'Rahim', email: 'r@x.bd', role: 'executive_committee', role_id: 2 },
  { id: 11, name: 'Karim', email: 'k@x.bd', role: 'executive_committee', role_id: 2 },
  { id: 12, name: 'Super', email: 's@x.bd', role: 'super_admin', role_id: 1 },
];

function setup(overrides: PermissionOverride[] = []) {
  const rbac = {
    listPermissions: vi.fn(() => of(PERMS)),
    listRoles: vi.fn(() => of(ROLES)),
    listUsers: vi.fn(() => of(USERS)),
    listUserOverrides: vi.fn(() => of(overrides)),
    updateRolePermissions: vi.fn((id: number, keys: string[]) =>
      of({ ...ROLES.find((r) => r.id === id)!, permission_keys: keys }),
    ),
    setUserOverrides: vi.fn((_id: number, o: PermissionOverride[]) => of(o)),
    createUser: vi.fn(),
    updateUserRole: vi.fn(),
  };
  TestBed.configureTestingModule({
    imports: [RoleManagementComponent],
    providers: [provideTranslateService(), { provide: RbacService, useValue: rbac }],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const fixture = TestBed.createComponent(RoleManagementComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  const q = <T extends Element = HTMLElement>(sel: string) => el.querySelector<T>(sel);
  const qa = <T extends Element = HTMLElement>(sel: string) => [...el.querySelectorAll<T>(sel)];
  const render = () => fixture.detectChanges();
  const roleButton = (name: string) =>
    qa<HTMLButtonElement>('[data-testid="role-item"]').find((b) => b.dataset['role'] === name)!;
  const permToggle = (key: string) =>
    q<HTMLInputElement>(`[data-testid="perm-toggle"][data-key="${key}"]`)!;
  return {
    fixture,
    el,
    q,
    qa,
    render,
    rbac,
    roleButton,
    permToggle,
    cmp: fixture.componentInstance,
  };
}

describe('role-permissions util', () => {
  it('diffs a role draft into per-key changes', () => {
    const changes = roleChanges(ROLES[1], withKeys(['member.manage'], ['finance.manage'], true));
    expect(changes).toEqual([
      {
        kind: 'role',
        roleId: 2,
        roleName: 'executive_committee',
        key: 'finance.manage',
        enabled: true,
      },
    ]);
  });

  it('derives override state from role keys plus overrides', () => {
    const o = withOverrideChoice([], 'finance.manage', 'grant');
    expect(overrideState(['member.manage'], o, 'finance.manage')).toBe('grant');
    expect(overrideState(['member.manage'], o, 'member.manage')).toBe('role');
    expect(overrideState(['member.manage'], [], 'membership.review')).toBe('none');
    expect(withOverrideChoice(o, 'finance.manage', 'inherit')).toEqual([]);
  });
});

describe('RoleManagementComponent', () => {
  it('lists roles with admin counts and locks the super admin role', () => {
    const { roleButton, render, permToggle, q } = setup();
    expect(roleButton('executive_committee').textContent).toContain('২');
    expect(roleButton('super_admin').querySelector('[data-testid="role-lock"]')).not.toBeNull();

    roleButton('super_admin').click();
    render();
    expect(permToggle('finance.manage').disabled).toBe(true);
    expect(permToggle('finance.manage').checked).toBe(true);
    expect(q('[data-testid="group-all"]')).toBeNull();
  });

  it('keeps toggles as a draft and shows the unsaved bar; cancel discards', () => {
    const { render, permToggle, q, rbac } = setup();
    permToggle('finance.manage').click();
    render();
    expect(rbac.updateRolePermissions).not.toHaveBeenCalled();
    expect(q('[data-testid="unsaved-bar"]')?.textContent).toContain('১টি পরিবর্তন সংরক্ষণ হয়নি');

    q<HTMLButtonElement>('[data-testid="unsaved-cancel"]')!.click();
    render();
    expect(q('[data-testid="unsaved-bar"]')).toBeNull();
    expect(permToggle('finance.manage').checked).toBe(false);
  });

  it('turns a whole group on with "সব চালু"', () => {
    const { render, qa, q, cmp } = setup();
    const members = qa<HTMLInputElement>('[data-testid="group-all"]').find(
      (i) => i.dataset['group'] === 'members',
    )!;
    expect(members.checked).toBe(false);
    members.click();
    render();
    expect(cmp.pendingChanges().map((c) => c.key)).toEqual(['membership.review']);
    expect(q('[data-testid="unsaved-bar"]')).not.toBeNull();
  });

  it('confirms the listed changes before saving the role', () => {
    const { render, permToggle, q, qa, rbac } = setup();
    permToggle('finance.manage').click();
    permToggle('member.manage').click();
    render();
    q<HTMLButtonElement>('[data-testid="unsaved-save"]')!.click();
    render();

    const items = qa('[data-testid="change-item"]');
    expect(items).toHaveLength(2);
    expect(items[0].textContent).toContain('finance.manage');
    expect(rbac.updateRolePermissions).not.toHaveBeenCalled();

    const confirm = qa<HTMLButtonElement>('.modal-actions .btn').at(-1)!;
    confirm.click();
    render();
    expect(rbac.updateRolePermissions).toHaveBeenCalledWith(2, ['finance.manage']);
    expect(q('[data-testid="unsaved-bar"]')).toBeNull();
  });

  it('keeps the draft and shows an error when saving fails', () => {
    const { render, permToggle, q, qa, rbac } = setup();
    rbac.updateRolePermissions.mockReturnValueOnce(throwError(() => new Error('x')));
    permToggle('finance.manage').click();
    render();
    q<HTMLButtonElement>('[data-testid="unsaved-save"]')!.click();
    render();
    qa<HTMLButtonElement>('.modal-actions .btn').at(-1)!.click();
    render();
    expect(q('[role="alert"]')).not.toBeNull();
    expect(q('[data-testid="unsaved-bar"]')).not.toBeNull();
  });

  it('shows per-admin override states and saves a new exception', async () => {
    const { render, q, qa, rbac, fixture } = setup([
      { permission_key: 'member.manage', granted: false },
    ]);
    q<HTMLButtonElement>('[data-testid="tab-overrides"]')!.click();
    render();
    expect(rbac.listUserOverrides).toHaveBeenCalledWith(10);

    const state = (key: string) =>
      q(`[data-testid="override-state"][data-key="${key}"]`)?.textContent?.trim();
    expect(state('member.manage')).toBe('বাতিল করা হয়েছে');
    expect(state('finance.manage')).toBe('অনুমতি নেই');

    const select = q<HTMLSelectElement>(
      '[data-testid="override-choice"][data-key="finance.manage"]',
    )!;
    select.value = 'grant';
    select.dispatchEvent(new Event('change'));
    render();
    expect(state('finance.manage')).toBe('অতিরিক্ত অনুমতি');
    await fixture.whenStable();
    render();
    expect(q<HTMLSelectElement>('#rm-override-user')!.disabled).toBe(true);

    q<HTMLButtonElement>('[data-testid="unsaved-save"]')!.click();
    render();
    expect(qa('[data-testid="change-item"]')).toHaveLength(1);
    qa<HTMLButtonElement>('.modal-actions .btn').at(-1)!.click();
    render();
    expect(rbac.setUserOverrides).toHaveBeenCalledWith(10, [
      { permission_key: 'member.manage', granted: false },
      { permission_key: 'finance.manage', granted: true },
    ]);
  });
});
