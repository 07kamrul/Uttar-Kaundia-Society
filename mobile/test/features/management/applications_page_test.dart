import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/today_entities.dart';
import 'package:kaundia_app/features/management/pages/applications_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockAdmin extends Mock implements AdminRepository {}

void main() {
  late _MockAdmin repo;
  setUp(() => repo = _MockAdmin());

  Widget page() => ApplicationsPage(
        can: (_) => true,
        todayRepository: repo,
        registrationsBuilder: (_) => const Text('REG'),
        membershipBuilder: (_) => const Text('MEM'),
      );
  Finder inTab(String tab, String text) =>
      find.descendant(of: find.byKey(Key('applicationsTab_$tab')), matching: find.text(text));

  testWidgets('each tab shows how many applications wait', (tester) async {
    when(repo.today).thenAnswer((_) async => const TodaySummary(
        applications: TodayApplications(registrationsPending: 4, membershipApplicationsOpen: 12, total: 16)));
    await pumpBn(tester, page());

    expect(inTab('registrations', '(৪)'), findsOneWidget);
    expect(inTab('membership', '(১২)'), findsOneWidget);
  });

  testWidgets('a count the server withholds is not shown as zero', (tester) async {
    when(repo.today).thenAnswer((_) async => const TodaySummary(
        applications: TodayApplications(membershipApplicationsOpen: 1, total: 1)));
    await pumpBn(tester, page());

    expect(inTab('membership', '(১)'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('applicationsTab_registrations')), matching: find.textContaining('(')),
        findsNothing);
  });

  testWidgets('the tabs work without the counts when these cannot be read', (tester) async {
    when(repo.today).thenThrow(const ApiException(type: ApiExceptionType.network));
    await pumpBn(tester, page());

    expect(find.textContaining('('), findsNothing);
    await tester.tap(find.byKey(const Key('applicationsTab_membership')));
    await tester.pumpAndSettle();
    expect(find.text('MEM'), findsOneWidget);
  });
}
