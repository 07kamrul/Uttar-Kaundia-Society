import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/format/bn_format.dart';
import 'package:kaundia_app/features/superadmin/pages/audit_log_page.dart';

import '../../support/json_api.dart';
import '../../support/pump_app.dart';

final _rows = [
  for (var i = 1; i <= 30; i++)
    {
      'id': i,
      'actor_admin_id': 3,
      'action': i == 30 ? 'delete.member' : 'approve.submission',
      'entity_type': i == 30 ? 'member' : 'submission',
      'entity_id': '$i',
      'detail': '{"status":"approved"}',
      'created_at': '2026-01-15T10:${i.toString().padLeft(2, '0')}:00Z',
    },
];

void main() {
  late JsonApi api;
  setUp(() => api = JsonApi({'/admin/audit-log': _rows.reversed.toList(), '/admin/rbac/users': const []}));

  testWidgets('times, counts and pages are in Bangla', (tester) async {
    await pumpPage(tester, const AuditLogPage(), api);
    expect(find.text(bnDateTime(DateTime.parse('2026-01-15T10:30:00Z').toLocal())), findsOneWidget);
    expect(find.textContaining('৩০'), findsWidgets);
    expect(find.textContaining(RegExp(r'^[১-৯] / [১-৯]$')), findsOneWidget);
  });

  testWidgets('an entry opens its details', (tester) async {
    await pumpPage(tester, const AuditLogPage(), api);
    await tapOn(tester, find.text('member #30'));
    expect(find.text(bnTexts.adminAuditLogDetailsTitle), findsOneWidget);
    expect(find.text('approved'), findsOneWidget);
    await tapOn(tester, find.text(bnTexts.adminAuditLogDetailsClose));
    expect(find.text(bnTexts.adminAuditLogDetailsTitle), findsNothing);
  });

  testWidgets('the action filter narrows the list and can be cleared', (tester) async {
    await pumpPage(tester, const AuditLogPage(), api);
    await tapOn(tester, find.widgetWithText(DropdownButtonFormField<String>, bnTexts.adminAuditLogFiltersAction));
    await tester.tap(find.text('delete.member').last);
    await tester.pumpAndSettle();
    expect(find.text('submission #29'), findsNothing);
    expect(find.text('member #30'), findsOneWidget);
    await tapOn(tester, find.text(bnTexts.superadminAuditClearFilters));
    expect(find.text('submission #29'), findsOneWidget);
  });

  testWidgets('a wide screen shows a table', (tester) async {
    await pumpPage(tester, const AuditLogPage(), api);
    useTallViewport(tester, width: 1300);
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a log that cannot be read offers to try again', (tester) async {
    api.answers.clear();
    await pumpPage(tester, const AuditLogPage(), api);
    expect(find.text(bnTexts.adminAuditLogErrorsLoadFailed), findsOneWidget);
  });
}
