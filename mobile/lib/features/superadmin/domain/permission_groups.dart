import 'rbac_entities.dart';

/// The headings permissions are shown under, with the resources they cover
/// (web role-permissions.util.ts). A resource nobody lists goes to [other], so
/// a new permission of the server is still shown.
enum PermissionCategory {
  access({'user', 'role', 'system', 'organization', 'audit'}),
  members({'member', 'membership', 'document'}),
  properties({'property', 'boundary', 'neighbour'}),
  feesFinance({'fee_settings', 'cost', 'finance'}),
  complaints({'complaint', 'request'}),
  content({'notice', 'event', 'resolution_book', 'roadmap'}),
  reports({'report'}),
  selfService({'profile'}),
  other({});

  const PermissionCategory(this.resources);

  final Set<String> resources;

  static PermissionCategory of(PermissionDef permission) =>
      values.firstWhere((c) => c.resources.contains(permission.resource), orElse: () => other);
}

class PermissionGroup {
  const PermissionGroup(this.category, this.permissions);

  final PermissionCategory category;
  final List<PermissionDef> permissions;
}

/// The permissions that match [search], under their headings.
List<PermissionGroup> groupPermissions(List<PermissionDef> permissions, [String search = '']) {
  final needle = search.trim().toLowerCase();
  final found = [
    for (final p in permissions)
      if (p.description.toLowerCase().contains(needle) || p.key.toLowerCase().contains(needle)) p,
  ];
  return [
    for (final category in PermissionCategory.values)
      if (found.where((p) => PermissionCategory.of(p) == category).toList() case final members
          when members.isNotEmpty)
        PermissionGroup(category, members),
  ];
}

/// One permission that saving would switch on or off for a role.
class RoleChange {
  const RoleChange({required this.role, required this.permissionKey, required this.isEnabled});

  final RoleDef role;
  final String permissionKey;
  final bool isEnabled;
}

List<RoleChange> roleChanges(RoleDef role, Set<String> draft) => [
      for (final key in draft)
        if (!role.permissionKeys.contains(key)) RoleChange(role: role, permissionKey: key, isEnabled: true),
      for (final key in role.permissionKeys)
        if (!draft.contains(key)) RoleChange(role: role, permissionKey: key, isEnabled: false),
    ];
