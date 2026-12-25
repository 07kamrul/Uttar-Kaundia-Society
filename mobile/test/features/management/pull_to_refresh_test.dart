import 'dart:async';

import 'package:dio/dio.dart' show ResponseType;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/auth/session.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/management/pages/config_lists_page.dart';
import 'package:kaundia_app/features/management/pages/events_management_page.dart';
import 'package:kaundia_app/features/management/pages/finance_management_page.dart';
import 'package:kaundia_app/features/management/pages/member_detail_page.dart';
import 'package:kaundia_app/features/management/pages/members_list_page.dart';
import 'package:kaundia_app/features/management/pages/notices_management_page.dart';
import 'package:kaundia_app/features/management/pages/property_requests_page.dart';
import 'package:kaundia_app/features/management/pages/roadmap_management_page.dart';
import 'package:kaundia_app/features/management/pages/society_costs_page.dart';
import 'package:kaundia_app/features/management/pages/submissions_list_page.dart';

import '../../support/json_api.dart';
import '../../support/pump_app.dart';

/// Holds every GET back while [gate] is set; then it fails like a lost
/// connection, which ends the loading just as an answer does.
class _GatedApi extends JsonApi {
  _GatedApi()
      : super(const {
          // The record has nothing to pull until it was read once.
          '/admin/members/7': {'id': 7, 'full_name': 'রহিম', 'status': 'approved'},
        });

  Completer<void>? gate;

  @override
  Future<dynamic> getUri(String path,
      {Map<String, dynamic>? query, ResponseType responseType = ResponseType.json}) async {
    await gate?.future;
    return super.getUri(path, query: query, responseType: responseType);
  }
}

void main() {
  const pages = <String, Widget>{
    'lists': ConfigListsPage(),
    'events': EventsManagementPage(),
    'finance': FinanceManagementPage(permissions: {'manage_finance'}),
    'member record': MemberDetailPage(id: '7'),
    'members': MembersListPage(),
    'notices': NoticesManagementPage(),
    'property requests': PropertyRequestsPage(),
    'roadmap': RoadmapManagementPage(),
    'society costs': SocietyCostsPage(),
    'registrations': SubmissionsListPage(),
  };

  for (final MapEntry(key: name, value: page) in pages.entries) {
    testWidgets('$name: the refresh spinner stays until the answer is there', (tester) async {
      await sl.reset();
      addTearDown(sl.reset);
      final api = _GatedApi();
      sl
        ..registerSingleton<ApiClient>(api)
        ..registerSingleton<SessionManager>(
            SessionManager()..set(const Session(accessToken: 't', role: 'admin', permissions: {'manage_finance'})));
      useTallViewport(tester);
      await tester.pumpWidget(appWith(page));
      await tester.pumpAndSettle();

      api.gate = Completer<void>();
      var finished = false;
      final refresh = tester.widget<RefreshIndicator>(find.byType(RefreshIndicator).first).onRefresh;
      unawaited(refresh().then((_) => finished = true));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(finished, isFalse, reason: 'still loading');

      api.gate!.complete();
      api.gate = null;
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(finished, isTrue);
      await tester.pumpAndSettle();
    });
  }
}
