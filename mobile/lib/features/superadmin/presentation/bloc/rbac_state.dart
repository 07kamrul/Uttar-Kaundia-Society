part of 'rbac_bloc.dart';


/// Which load/save failed — the page maps each to its localized message,
/// mirroring the Angular `admin.roleManagement.errors.*` keys.
enum RbacErrorKind {
  loadPermissions,
  loadRoles,
  loadUsers,
  saveChange,
  createUser,
  assignRole,
  loadOverrides,
  saveOverrides,
}

enum RbacStatus { initial, loading, ready, failure }

enum OverridesStatus { initial, loading, ready, failure }

class RbacState extends Equatable {
  const RbacState({
    this.status = RbacStatus.initial,
    this.errorKind,
    this.permissions = const [],
    this.roles = const [],
    this.users = const [],
    this.selectedRoleId,
    this.roleDrafts = const {},
    this.savingMatrix = false,
    this.matrixSaveError = false,
    this.selectedUserId,
    this.roleAssignDraft = '',
    this.savingRoleAssign = false,
    this.roleAssignError = false,
    this.overrides = const [],
    this.overridesStatus = OverridesStatus.initial,
    this.overrideDraftKey = '',
    this.overrideDraftGranted = true,
    this.savingOverrides = false,
    this.overridesError = false,
    this.creatingUser = false,
    this.createUserError,
    this.createUserSuccess,
  });

  final RbacStatus status;
  final RbacErrorKind? errorKind;
  final List<PermissionDef> permissions;
  final List<RoleDef> roles;
  final List<AdminUser> users;

  // Permission matrix editor.
  final String? selectedRoleId;

  /// Unsaved permission keys per role id; a role without an entry is unchanged.
  final Map<String, Set<String>> roleDrafts;
  final bool savingMatrix;
  final bool matrixSaveError;

  // User management.
  final String? selectedUserId;
  final String roleAssignDraft;
  final bool savingRoleAssign;
  final bool roleAssignError;
  final List<PermissionOverride> overrides;
  final OverridesStatus overridesStatus;
  final String overrideDraftKey;
  final bool overrideDraftGranted;
  final bool savingOverrides;
  final bool overridesError;
  final bool creatingUser;
  final String? createUserError;
  final String? createUserSuccess;

  bool get hasUsers => users.isNotEmpty;

  RoleDef? get selectedRole =>
      roles.where((r) => r.id == selectedRoleId)._first;

  AdminUser? get selectedUser =>
      users.where((u) => u.id == selectedUserId)._first;

  Set<String> keysOf(RoleDef role) => roleDrafts[role.id] ?? role.permissionKeys.toSet();

  /// What the selected role would have after saving.
  Set<String> get draftKeys => switch (selectedRole) {
        null => const {},
        final role => keysOf(role),
      };

  /// Everything saving would change, over all roles.
  List<RoleChange> get changes => [for (final role in roles) ...roleChanges(role, keysOf(role))];

  /// How many administrators have the role; null when the list was not read.
  int? peopleWith(RoleDef role) => hasUsers ? users.where((u) => u.role == role.name).length : null;

  RbacState copyWith({
    RbacStatus? status,
    RbacErrorKind? errorKind,
    bool clearErrorKind = false,
    List<PermissionDef>? permissions,
    List<RoleDef>? roles,
    List<AdminUser>? users,
    String? selectedRoleId,
    Map<String, Set<String>>? roleDrafts,
    bool? savingMatrix,
    bool? matrixSaveError,
    String? selectedUserId,
    String? roleAssignDraft,
    bool? savingRoleAssign,
    bool? roleAssignError,
    List<PermissionOverride>? overrides,
    OverridesStatus? overridesStatus,
    String? overrideDraftKey,
    bool? overrideDraftGranted,
    bool? savingOverrides,
    bool? overridesError,
    bool? creatingUser,
    String? createUserError,
    bool clearCreateUserError = false,
    String? createUserSuccess,
    bool clearCreateUserSuccess = false,
  }) {
    return RbacState(
      status: status ?? this.status,
      errorKind: clearErrorKind ? null : (errorKind ?? this.errorKind),
      permissions: permissions ?? this.permissions,
      roles: roles ?? this.roles,
      users: users ?? this.users,
      selectedRoleId: selectedRoleId ?? this.selectedRoleId,
      roleDrafts: roleDrafts ?? this.roleDrafts,
      savingMatrix: savingMatrix ?? this.savingMatrix,
      matrixSaveError: matrixSaveError ?? this.matrixSaveError,
      selectedUserId: selectedUserId ?? this.selectedUserId,
      roleAssignDraft: roleAssignDraft ?? this.roleAssignDraft,
      savingRoleAssign: savingRoleAssign ?? this.savingRoleAssign,
      roleAssignError: roleAssignError ?? this.roleAssignError,
      overrides: overrides ?? this.overrides,
      overridesStatus: overridesStatus ?? this.overridesStatus,
      overrideDraftKey: overrideDraftKey ?? this.overrideDraftKey,
      overrideDraftGranted: overrideDraftGranted ?? this.overrideDraftGranted,
      savingOverrides: savingOverrides ?? this.savingOverrides,
      overridesError: overridesError ?? this.overridesError,
      creatingUser: creatingUser ?? this.creatingUser,
      createUserError: clearCreateUserError ? null : (createUserError ?? this.createUserError),
      createUserSuccess:
          clearCreateUserSuccess ? null : (createUserSuccess ?? this.createUserSuccess),
    );
  }

  @override
  List<Object?> get props => [
        status,
        errorKind,
        permissions,
        roles,
        users,
        selectedRoleId,
        roleDrafts,
        savingMatrix,
        matrixSaveError,
        selectedUserId,
        roleAssignDraft,
        savingRoleAssign,
        roleAssignError,
        overrides,
        overridesStatus,
        overrideDraftKey,
        overrideDraftGranted,
        savingOverrides,
        overridesError,
        creatingUser,
        createUserError,
        createUserSuccess,
      ];
}
