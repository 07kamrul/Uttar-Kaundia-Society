import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/auth/session.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/helpline/helpline_repository.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/management/pages/config_lists_page.dart';
import 'package:kaundia_app/features/management/pages/property_requests_page.dart';

import 'package:kaundia_app/shared/widgets/widgets.dart';

import '../../../support/json_api.dart';
import '../../../support/pump_app.dart';

const _items = [
  {'id': 7, 'category': 'property_type', 'value': 'land', 'label': 'জমি', 'sort_order': 1, 'is_active': 1},
  {'id': 8, 'category': 'property_type', 'value': 'flat', 'label': 'ফ্ল্যাট', 'sort_order': 2, 'is_active': 0},
];
const _request = {
  'id': 6,
  'action': 'edit',
  'property_id': 77,
  'payload': {
    'property_type': ['জমি'],
    'khatian_no': 'KH-1',
    'land_quantity': '10',
    'ownership': 'যৌথ',
    'co_owners': <dynamic>[],
    'docs': <dynamic>[],
  },
  'status': 'pending',
  'created_at': '2026-01-05T06:00:00Z',
  'member_name': 'রহিম',
  'member_code': 'KND-1',
};

void main() {
  late JsonApi api;
  setUp(() => api = JsonApi({
        '/admin/config-lists': _items,
        '/admin/property-requests': const [_request],
        '/public/helpline': const <String, dynamic>{},
      }, writeAnswers: {
        '/admin/config-lists': _items.first,
        '/admin/config-lists/7': _items.first,
        '/admin/property-requests/6/approve': {..._request, 'status': 'approved'},
        '/admin/property-requests/6/cancel': {..._request, 'status': 'cancelled', 'cancel_reason': 'ভুল'},
      }));

  group('config lists', () {
    Future<void> open(WidgetTester tester, {bool canManage = true}) async {
      await sl.reset();
      addTearDown(sl.reset);
      sl
        ..registerSingleton<ApiClient>(api)
        ..registerSingleton<HelplineRepository>(HelplineRepository(apiClient: api))
        ..registerSingleton<SessionManager>(SessionManager()
          ..set(Session(accessToken: 't', role: 'admin', permissions: {if (canManage) 'manage_system_config'})));
      await pumpBn(tester, const ConfigListsPage());
    }

    testWidgets('an added item is sent and the fields are emptied', (tester) async {
      await open(tester);
      final value = find.widgetWithText(TextFormField, bnTexts.adminConfigListsFormValue);
      await tester.enterText(value, 'shop');
      await tester.enterText(find.widgetWithText(TextFormField, bnTexts.adminConfigListsFormLabel), 'দোকান');
      await tapOn(tester, find.text(bnTexts.adminConfigListsFormSubmit));
      expect(api.writes.single.$3, containsPair('label', 'দোকান'));
      expect(tester.widget<TextFormField>(value).controller!.text, isEmpty);
    });

    testWidgets('without the right to manage there is only the list', (tester) async {
      await open(tester, canManage: false);
      expect(find.textContaining('জমি'), findsWidgets);
      expect(find.text(bnTexts.adminConfigListsAddItem), findsNothing);
    });

    testWidgets('a list that cannot be read offers to try again', (tester) async {
      api.answers.remove('/admin/config-lists');
      await open(tester);
      expect(find.text(bnTexts.adminConfigListsErrorsLoadFailed), findsOneWidget);
    });
  });

  group('property requests', () {
    Future<void> open(WidgetTester tester) => pumpPage(tester, const PropertyRequestsPage(), api);

    testWidgets('a request shows who asked and when', (tester) async {
      await open(tester);
      expect(find.text('রহিম KND-1'), findsOneWidget);
      expect(find.text('৫ জানুয়ারি ২০২৬'), findsOneWidget);
    });

    testWidgets('approving asks first', (tester) async {
      await open(tester);
      await tapOn(tester, find.text(bnTexts.adminPropertyRequestsApproveButton));
      expect(api.writes, isEmpty);
      await tapOn(tester, find.text(bnTexts.adminPropertyRequestsApproveModalConfirmLabel).last);
      expect(api.writes.single.$2, '/admin/property-requests/6/approve');
    });

    testWidgets('cancelling needs a reason', (tester) async {
      await open(tester);
      await tapOn(tester, find.widgetWithText(AppButton, bnTexts.adminPropertyRequestsCancelButton));
      await tapOn(tester, find.text(bnTexts.adminPropertyRequestsCancelModalConfirmLabel).last);
      expect(api.writes, isEmpty);
      await tester.enterText(find.byType(TextField).last, 'ভুল দাগ');
      await tapOn(tester, find.text(bnTexts.adminPropertyRequestsCancelModalConfirmLabel).last);
      expect(api.writes.single.$2, '/admin/property-requests/6/cancel');
    });

    testWidgets('a queue that cannot be read offers to try again', (tester) async {
      api.answers.clear();
      await open(tester);
      expect(find.text(bnTexts.adminPropertyRequestsErrorsLoadFailed), findsOneWidget);
    });
  });
}
