import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/helpline/helpline_repository.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/dashboard/data/public_stats_repository.dart';
import 'package:kaundia_app/features/home/home_page.dart';

import '../../support/json_api.dart';
import '../../support/pump_app.dart';
import '../public_content/public_pages_test.dart' show event, notice;

const _future = '2099-04-06T18:30:00';

Future<void> open(WidgetTester tester, Map<String, Object?> answers) async {
  await sl.reset();
  addTearDown(sl.reset);
  final api = JsonApi(answers);
  sl
    ..registerSingleton<ApiClient>(api)
    ..registerSingleton<PublicStatsRepository>(PublicStatsRepositoryImpl(apiClient: api))
    ..registerSingleton(HelplineRepository(apiClient: api));
  useTallViewport(tester, height: 4000);
  await tester.pumpWidget(appWith(const HomePage()));
  await tester.pumpAndSettle();
}

void main() {
  final t = bnTexts;

  testWidgets('shows how it works, three notices and two upcoming events', (tester) async {
    await open(tester, {
      '/public/stats': {'pending_count': 3, 'approved_count': 42, 'monthly_subscription_total': 1200},
      '/public/notices': [for (var i = 1; i <= 4; i++) notice(i)],
      '/public/events': [event(8, '2020-01-01T10:00:00'), for (var i = 1; i <= 3; i++) event(i, _future)],
    });
    expect(find.text(t.homeLandingHowTitle), findsOneWidget);
    expect(find.text('১. ${t.homeStepsApplyTitle}'), findsOneWidget);
    expect(find.text('৪২'), findsOneWidget);
    expect(find.text('নোটিশ-3'), findsOneWidget);
    expect(find.text('নোটিশ-4'), findsNothing);
    expect(find.text('অনুষ্ঠান-2'), findsOneWidget);
    expect(find.text('অনুষ্ঠান-3'), findsNothing);
    expect(find.text('অনুষ্ঠান-8'), findsNothing);
    expect(find.text(t.homeLandingAllNotices), findsOneWidget);
    expect(find.text(t.homeLandingAllEvents), findsOneWidget);
  });

  testWidgets('says when there is nothing to show', (tester) async {
    await open(tester, {'/public/notices': [], '/public/events': []});
    expect(find.text(t.homeNoNotice), findsOneWidget);
    expect(find.text(t.homeNoEvent), findsOneWidget);
  });

  testWidgets('one part failing leaves the other readable', (tester) async {
    await open(tester, {'/public/notices': [notice(1)]});
    expect(find.text('নোটিশ-1'), findsOneWidget);
    expect(find.text(t.eventsErrorsLoadFailed), findsOneWidget);
  });

  testWidgets('offers the helpline only when a number is set', (tester) async {
    await open(tester, {'/public/notices': [], '/public/events': []});
    expect(find.text(t.helpCall), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await open(tester, {
      '/public/notices': [],
      '/public/events': [],
      '/public/helpline': {'phone': '01712345678', 'whatsapp': null, 'hours_text': null, 'enabled': true},
    });
    expect(find.text(t.helpFab), findsOneWidget);
    expect(find.text(t.homeLandingHelpSubtitle), findsOneWidget);
    expect(find.text(t.helpCall), findsOneWidget);
    expect(find.text(t.helpWhatsapp), findsNothing);
  });
}
