import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import type { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';

export interface PermissionDef {
  key: string;
  resource: string;
  action: string;
  description: string;
}

export interface RoleDef {
  id: number;
  name: string;
  description: string | null;
  permission_keys: string[];
}

export interface PermissionOverride {
  permission_key: string;
  granted: boolean;
}

export interface AdminUserDef {
  id: number;
  name: string;
  email: string;
  role: string;
  role_id: number | null;
}

export interface AdminUserCreate {
  name: string;
  email: string;
  password: string;
  role: string;
  role_id: number | null;
}

@Injectable({ providedIn: 'root' })
export class RbacService {
  private readonly http = inject(HttpClient);

  private base = `${environment.apiBaseUrl}/admin/rbac`;

  listPermissions(): Observable<PermissionDef[]> {
    return this.http.get<PermissionDef[]>(`${this.base}/permissions`);
  }

  listRoles(): Observable<RoleDef[]> {
    return this.http.get<RoleDef[]>(`${this.base}/roles`);
  }

  updateRolePermissions(roleId: number, permissionKeys: string[]): Observable<RoleDef> {
    return this.http.put<RoleDef>(`${this.base}/roles/${roleId}/permissions`, {
      permission_keys: permissionKeys,
    });
  }

  listUsers(): Observable<AdminUserDef[]> {
    return this.http.get<AdminUserDef[]>(`${this.base}/users`);
  }

  listUserOverrides(userId: number): Observable<PermissionOverride[]> {
    return this.http.get<PermissionOverride[]>(`${this.base}/users/${userId}/overrides`);
  }

  setUserOverrides(
    userId: number,
    overrides: PermissionOverride[],
  ): Observable<PermissionOverride[]> {
    return this.http.put<PermissionOverride[]>(`${this.base}/users/${userId}/overrides`, overrides);
  }

  createUser(user: AdminUserCreate): Observable<AdminUserDef> {
    return this.http.post<AdminUserDef>(`${this.base}/users`, user);
  }

  updateUserRole(userId: number, role: string, roleId: number | null): Observable<AdminUserDef> {
    return this.http.patch<AdminUserDef>(`${this.base}/users/${userId}/role`, {
      role,
      role_id: roleId,
    });
  }
}
