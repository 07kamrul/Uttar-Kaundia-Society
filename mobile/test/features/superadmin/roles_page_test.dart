import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/superadmin/pages/roles_page.dart';

import 'package:kaundia_app/shared/widgets/widgets.dart';

import '../../support/json_api.dart';

const _role = {'id': 2, 'name': 'administrator', 'description': 'অফিস', 'permission_keys': ['notice.view']};

void main() {
  late JsonApi api;
  setUp(() => api = JsonApi({
        '/admin/rbac/permissions': const [
          {'key': 'notice.view', 'resource': 'notice', 'action': 'view', 'description': 'নোটিশ দেখা'},
          {'key': 'notice.edit', 'resource': 'notice', 'action': 'edit', 'description': 'নোটিশ লেখা'},
        ],
        '/admin/rbac/roles': const [
          _role,
          {'id': 1, 'name': 'super_admin', 'description': null, 'permission_keys': <String>[]},
        ],
        '/admin/rbac/users': const [
          {'id': 4, 'name': 'করিম', 'email': 'k@example.com', 'role': 'administrator'},
        ],
        '/admin/rbac/users/4/overrides': const [
          {'permission_key': 'notice.edit', 'granted': true},
        ],
      }, writeAnswers: {
        '/admin/rbac/roles/2/permissions': {..._role, 'permission_keys': const ['notice.view', 'notice.edit']},
        '/admin/rbac/users': {'id': 5, 'name': 'নতুন', 'email': 'n@example.com', 'role': 'administrator'},
        '/admin/rbac/users/4/role': {'id': 4, 'name': 'করিম', 'email': 'k@example.com', 'role': 'administrator'},
      }));
  Future<void> open(WidgetTester tester) => pumpPage(tester, const RolesPage(), api);

  Future<void> openUsers(WidgetTester tester) async {
    await open(tester);
    await tapOn(tester, find.text(bnTexts.superadminTabsUsers));
  }

  final t = bnTexts;
  Finder role(String name) => find.ancestor(of: find.textContaining(name), matching: find.byType(ChoiceChip));
  Finder permission(String text) => find.widgetWithText(AppCheckbox, text);
  Future<void> openContent(WidgetTester tester) async {
    if (permission('নোটিশ লেখা').evaluate().isEmpty) {
      await tapOn(tester, find.text(t.adminRoleManagementCategoriesContent));
    }
  }

  testWidgets('roles and groups have readable names, counts and people', (tester) async {
    await open(tester);
    expect(find.text('administrator'), findsNothing);
    expect(role('${t.adminRoleManagementRolesAdministrator} · ${t.adminRoleManagementRoleListMemberCount('১')}'), findsOneWidget);
    expect(role('${t.adminRoleManagementRolesSuperAdmin} · ${t.adminRoleManagementRoleListMemberCount('০')}'), findsOneWidget);
    expect(find.text(t.adminRoleManagementCategoriesContent), findsOneWidget);
    // Opens on the first role that can be edited.
    expect(find.text(t.adminRoleManagementEnabledCount('২', '১')), findsOneWidget);
  });

  testWidgets('a change is listed and only saved after a yes', (tester) async {
    await open(tester);
    await openContent(tester);
    expect(find.text(t.adminRoleManagementUnsavedSave), findsNothing);
    await tapOn(tester, permission('নোটিশ লেখা'));
    expect(find.text(t.adminRoleManagementUnsavedCount('১')), findsOneWidget);
    await tapOn(tester, find.text(t.adminRoleManagementUnsavedSave));
    final dialog = find.byType(AlertDialog);
    expect(find.descendant(of: dialog, matching: find.text(t.adminRoleManagementConfirmTitle)), findsOneWidget);
    expect(find.descendant(of: dialog, matching: find.textContaining('নোটিশ লেখা')), findsOneWidget);
    expect(find.descendant(of: dialog, matching: find.textContaining(t.adminRoleManagementConfirmEnabled)), findsOneWidget);
    expect(api.writes, isEmpty);
    await tapOn(tester, find.descendant(of: dialog, matching: find.text(t.adminRoleManagementUnsavedSave)));
    expect(api.writes.single.$2, '/admin/rbac/roles/2/permissions');
    expect((api.writes.single.$3! as Map)['permission_keys'], unorderedEquals(['notice.view', 'notice.edit']));
    expect(find.text(t.adminRoleManagementUnsavedSave), findsNothing);
  });

  testWidgets('cancel puts the permissions back', (tester) async {
    await open(tester);
    await openContent(tester);
    await tapOn(tester, permission('নোটিশ লেখা'));
    await tapOn(tester, find.text(t.adminRoleManagementUnsavedCancel));
    expect(find.text(t.adminRoleManagementEnabledCount('২', '১')), findsOneWidget);
    expect(find.text(t.adminRoleManagementUnsavedCount('১')), findsNothing);
  });

  testWidgets('looking at another role keeps the unsaved change', (tester) async {
    await open(tester);
    await openContent(tester);
    await tapOn(tester, permission('নোটিশ লেখা'));
    await tapOn(tester, role(t.adminRoleManagementRolesSuperAdmin));
    expect(find.text(t.adminRoleManagementUnsavedCount('১')), findsOneWidget);
    await tapOn(tester, role(t.adminRoleManagementRolesAdministrator));
    expect(find.text(t.adminRoleManagementEnabledCount('২', '২')), findsOneWidget);
  });

  testWidgets('a whole group is switched on and off at once', (tester) async {
    await open(tester);
    await openContent(tester);
    await tapOn(tester, find.byKey(const Key('groupAll_content')));
    expect(find.text(t.adminRoleManagementEnabledCount('২', '২')), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('groupAll_content')));
    expect(find.text(t.adminRoleManagementEnabledCount('২', '০')), findsOneWidget);
  });

  testWidgets('permissions can be searched', (tester) async {
    await open(tester);
    await tester.enterText(find.widgetWithText(TextField, t.adminRoleManagementSearchPlaceholder), 'লেখা');
    await tester.pumpAndSettle();
    // Found permissions are open at once, not hidden in a closed group.
    expect(permission('নোটিশ লেখা'), findsOneWidget);
    expect(permission('নোটিশ দেখা'), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'xyz');
    await tester.pumpAndSettle();
    expect(find.text(t.adminRoleManagementNoSearchResults), findsOneWidget);
  });

  testWidgets('a failed save keeps the change and says so', (tester) async {
    await open(tester);
    await openContent(tester);
    await tapOn(tester, permission('নোটিশ লেখা'));
    api.failWrites = true;
    await tapOn(tester, find.text(t.adminRoleManagementUnsavedSave));
    await tapOn(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(t.adminRoleManagementUnsavedSave)));
    expect(find.text(t.adminRoleManagementErrorsSaveChangeFailed), findsOneWidget);
    expect(find.text(t.adminRoleManagementUnsavedCount('১')), findsOneWidget);
  });

  testWidgets('the super admin role cannot be changed', (tester) async {
    await open(tester);
    await tapOn(tester, role(t.adminRoleManagementRolesSuperAdmin));
    expect(find.text(t.adminRoleManagementSuperAdminNote), findsOneWidget);
    expect(find.text(t.adminRoleManagementEnabledCount('২', '২')), findsOneWidget);
    expect(find.byKey(const Key('groupAll_content')), findsNothing);
  });

  testWidgets('a new administrator is created', (tester) async {
    await openUsers(tester);
    Future<void> type(String label, String text) =>
        tester.enterText(find.widgetWithText(TextField, label), text);
    await type(bnTexts.adminRoleManagementCreateAdminNameLabel, 'নতুন');
    await type(bnTexts.adminRoleManagementCreateAdminEmailLabel, 'n@example.com');
    await type(bnTexts.adminRoleManagementCreateAdminPasswordLabel, 'Example-pass-1');
    await tapOn(tester, find.text(bnTexts.adminRoleManagementCreateAdminSubmitButton));
    expect(api.writes.single.$2, '/admin/rbac/users');
    expect(api.writes.single.$3, containsPair('email', 'n@example.com'));
  });

  testWidgets('choosing a user shows the extra permissions', (tester) async {
    await openUsers(tester);
    await tapOn(tester, find.widgetWithText(DropdownButtonFormField<String>, bnTexts.adminRoleManagementUserOverridesUserLabel));
    await tester.tap(find.text('করিম (k@example.com)').last);
    await tester.pumpAndSettle();
    expect(find.text(t.adminRoleManagementOverrideRoleNow(t.adminRoleManagementRolesAdministrator)), findsOneWidget);
    expect(find.textContaining('নোটিশ লেখা'), findsWidgets);
    final saveRole = find.text(bnTexts.adminRoleManagementUserOverridesSaveRoleButton);
    await tapOn(tester, saveRole);
    expect(api.writes, isEmpty, reason: 'the role is the same');
    await tapOn(tester, find.widgetWithText(DropdownButtonFormField<String>, bnTexts.adminRoleManagementUserOverridesAssignRoleLabel));
    await tester.tap(find.text(bnTexts.superadminRoleExecutiveCommittee).last);
    await tester.pumpAndSettle();
    await tapOn(tester, saveRole);
    expect(api.writes.single.$2, '/admin/rbac/users/4/role');
  });

  testWidgets('roles that cannot be read offer to try again', (tester) async {
    api.answers.remove('/admin/rbac/roles');
    await open(tester);
    expect(find.text(bnTexts.adminRoleManagementErrorsLoadRolesFailed), findsOneWidget);
  });
}
