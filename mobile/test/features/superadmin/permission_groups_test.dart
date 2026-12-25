import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/superadmin/domain/permission_groups.dart';
import 'package:kaundia_app/features/superadmin/domain/rbac_entities.dart';

PermissionDef _p(String key, [String description = '']) =>
    PermissionDef(key: key, resource: key.split('.').first, action: 'x', description: description);

void main() {
  final all = [_p('notice.view', 'নোটিশ দেখা'), _p('newthing.view', 'নতুন'), _p('user.view', 'User list'), _p('event.edit')];

  test('groups by category in a fixed order; an unknown one is still shown', () {
    final groups = groupPermissions(all);
    expect(groups.map((g) => g.category), [PermissionCategory.access, PermissionCategory.content, PermissionCategory.other]);
    expect(groups[1].permissions.map((p) => p.key), ['notice.view', 'event.edit']);
  });

  test('the search looks at the description and the key, in any case', () {
    expect(groupPermissions(all, ' USER ').single.permissions.single.key, 'user.view');
    expect(groupPermissions(all, 'নোটিশ').single.permissions.single.key, 'notice.view');
    expect(groupPermissions(all, 'zzz'), isEmpty);
  });

  test('changes list what goes on and what goes off', () {
    const role = RoleDef(id: '2', name: 'administrator', description: null, permissionKeys: ['a.x', 'b.x']);
    expect(roleChanges(role, {'b.x', 'c.x'}).map((c) => (c.role.id, c.permissionKey, c.isEnabled)),
        [('2', 'c.x', true), ('2', 'a.x', false)]);
    expect(roleChanges(role, {'b.x', 'a.x'}), isEmpty);
  });
}
