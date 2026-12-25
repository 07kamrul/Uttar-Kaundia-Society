import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/format/bn_format.dart';
import 'package:kaundia_app/features/management/pages/events_management_page.dart';
import 'package:kaundia_app/features/management/pages/notices_management_page.dart';
import 'package:kaundia_app/features/management/presentation/widgets/management_page_kit.dart';

import '../../../support/json_api.dart';

const _notice = {
  'id': 2,
  'title': 'পানি বন্ধ থাকবে',
  'body': 'শনিবার সকালে',
  'category_id': 3,
  'is_published': true,
  'is_members_only': true,
  'publish_at': '2026-05-01T06:00:00Z',
  'created_at': '2026-05-01T06:00:00Z',
  'updated_at': '2026-05-01T06:00:00Z',
};
const _event = {
  'id': 4,
  'title': 'বার্ষিক সভা',
  'description': 'সবাই আসবেন',
  'location': 'ক্লাব ঘর',
  'category_id': 3,
  'start_at': '2026-06-01T10:00:00Z',
  'end_at': '2026-06-01T12:00:00Z',
  'is_published': false,
  'is_members_only': false,
  'created_at': '2026-05-01T06:00:00Z',
  'updated_at': '2026-05-01T06:00:00Z',
};
const _categories = [
  {'id': 3, 'category': 'content_category', 'value': 'general', 'label': 'সাধারণ', 'sort_order': 1, 'is_active': 1},
];

String _when(String iso) => bnDateTime(DateTime.parse(iso).toLocal());
final _inSheet = find.byType(FormSheet);

void main() {
  late JsonApi api;
  setUp(() => api = JsonApi({
        '/admin/notices': const [_notice],
        '/admin/events': const [_event],
        '/admin/config-lists': _categories,
      }, writeAnswers: const {
        '/admin/notices': _notice,
        '/admin/notices/2': _notice,
        '/admin/events': _event,
        '/admin/events/4': _event,
      }));

  group('notices', () {
    Future<void> open(WidgetTester tester) => pumpPage(tester, const NoticesManagementPage(), api);

    testWidgets('a notice shows its category and a readable time', (tester) async {
      await open(tester);
      expect(find.text('পানি বন্ধ থাকবে'), findsOneWidget);
      expect(find.text('সাধারণ'), findsWidgets);
      expect(find.text(_when('2026-05-01T06:00:00Z')), findsOneWidget);
    });

    testWidgets('a new notice is sent with its title and text', (tester) async {
      await open(tester);
      await tapOn(tester, find.text(bnTexts.adminNoticesCreate));
      await tester.enterText(find.widgetWithText(TextField, bnTexts.adminNoticesFormTitle), 'নতুন');
      await tester.enterText(find.widgetWithText(TextField, bnTexts.adminNoticesFormBody), 'লেখা');
      await tester.pump();
      await tapOn(tester, find.text(bnTexts.adminNoticesFormCreate));
      final (method, path, body) = api.writes.single;
      expect((method, path), ('POST', '/admin/notices'));
      expect(body, containsPair('title', 'নতুন'));
      expect(_inSheet, findsNothing);
    });

    testWidgets('a failed save says so inside the open form', (tester) async {
      api.failWrites = true;
      await open(tester);
      await tapOn(tester, find.byIcon(Icons.edit_outlined));
      await tapOn(tester, find.text(bnTexts.commonSave));
      expect(find.descendant(of: _inSheet, matching: find.text(bnTexts.adminNoticesErrorsSaveFailed)), findsOneWidget);
    });

    testWidgets('delete asks first', (tester) async {
      await open(tester);
      await tapOn(tester, find.byIcon(Icons.delete_outline));
      expect(api.writes, isEmpty);
      await tapOn(tester, find.text(bnTexts.adminNoticesDeleteModalConfirmLabel).last);
      expect(api.writes.single.$1, 'DELETE');
    });

    testWidgets('a list that cannot be read offers to try again', (tester) async {
      api.answers.remove('/admin/notices');
      await open(tester);
      expect(find.text(bnTexts.adminNoticesErrorsLoadFailed), findsOneWidget);
    });
  });

  group('events', () {
    Future<void> open(WidgetTester tester) => pumpPage(tester, const EventsManagementPage(), api);

    testWidgets('an event shows its place and readable times', (tester) async {
      await open(tester);
      expect(find.text('ক্লাব ঘর'), findsOneWidget);
      expect(find.text('${_when('2026-06-01T10:00:00Z')} → ${_when('2026-06-01T12:00:00Z')}'), findsOneWidget);
    });

    testWidgets('an event without a start is not sent', (tester) async {
      await open(tester);
      await tapOn(tester, find.text(bnTexts.adminEventsCreate));
      await tester.enterText(find.widgetWithText(TextField, bnTexts.adminEventsFormTitle), 'সভা');
      await tester.pump();
      await tapOn(tester, find.text(bnTexts.adminEventsFormCreate));
      expect(find.text(bnTexts.adminEventsFormStartAtRequired), findsOneWidget);
      expect(api.writes, isEmpty);
    });

    testWidgets('an edited event keeps its times', (tester) async {
      await open(tester);
      await tapOn(tester, find.byIcon(Icons.edit_outlined));
      await tapOn(tester, find.text(bnTexts.commonSave));
      final (method, path, body) = api.writes.single;
      expect((method, path), ('PATCH', '/admin/events/4'));
      expect(DateTime.parse((body! as Map)['start_at'] as String), DateTime.utc(2026, 6, 1, 10));
    });

    testWidgets('a failed save says so inside the open form', (tester) async {
      api.failWrites = true;
      await open(tester);
      await tapOn(tester, find.byIcon(Icons.edit_outlined));
      await tapOn(tester, find.text(bnTexts.commonSave));
      expect(find.descendant(of: _inSheet, matching: find.text(bnTexts.adminEventsErrorsSaveFailed)), findsOneWidget);
    });
  });
}
