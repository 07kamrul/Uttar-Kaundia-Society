import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/network/api_error_messages.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/governance/domain/governance_entities.dart';
import 'package:kaundia_app/features/home/domain/my_land.dart';
import 'package:kaundia_app/features/home/my_land_hub_page.dart';
import 'package:kaundia_app/features/home/organisation_hub_page.dart';
import 'package:kaundia_app/features/member/data/member_repository.dart';
import 'package:kaundia_app/features/member/domain/member_entities.dart';
import 'package:kaundia_app/l10n/app_localizations.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/flags.dart';
import '../../support/pump_app.dart';

class _MockRepo extends Mock implements MemberRepository {}

const _routes = [
  '/neighbours', '/notices', '/elections', '/petitions', '/property-requests/new', '/property-requests/7/edit',
];

Future<void> _pump(WidgetTester tester, Widget page) async {
  useTallViewport(tester);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, __) => Scaffold(body: page)),
    for (final r in _routes) GoRoute(path: r, builder: (_, __) => Text('page:$r')),
  ]);
  await tester.pumpWidget(MaterialApp.router(
    routerConfig: router,
    locale: const Locale('bn'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
  ));
  await tester.pumpAndSettle();
}

MemberProperty _property(String id, {String? cs = '412', List<MemberPropertyDoc> docs = const []}) => MemberProperty(
      id: id,
      propertyType: const ['জমি'],
      khatianNo: '55',
      dagNoCs: cs,
      landQuantity: '5',
      jointOwnerCount: 3,
      coOwners: const [],
      applicableDocs: docs,
    );

MemberPropertyRequest _request(String propertyId, PropertyRequestStatus status) => MemberPropertyRequest(
      id: '1',
      action: PropertyRequestAction.edit,
      propertyId: propertyId,
      payload: const PropertyRequestPayload(propertyType: [], coOwners: [], docs: []),
      status: status,
      cancelReason: null,
      reviewedAt: null,
      createdAt: '2026-10-01',
    );

MemberProfile _profile(List<MemberProperty> properties) => MemberProfile(
      memberId: 'M', status: 'approved', fullName: 'র', fatherOrHusband: 'ক', mother: 'খ', dob: '1990-01-01',
      mobile: '+8801712345678', memberPhotoUrl: '', receiptPhotoUrl: '', properties: properties, nominees: const [],
    );

Election _election(int id, String status) => Election(
      id: id,
      title: 'নির্বাচন $id',
      nominationStart: '2026-12-01',
      nominationEnd: '2026-12-20',
      votingStart: '2026-12-25',
      votingEnd: '2026-12-31',
      status: status,
    );

void main() {
  final bn = AppLocalizationsBn();

  group('propertyStatus', () {
    test('a waiting request wins, then a missing dag, else approved', () {
      final noDag = _property('7', cs: null);
      expect(propertyStatus(noDag, [_request('7', PropertyRequestStatus.pending)]), PropertyCardStatus.pending);
      expect(propertyStatus(noDag, [_request('8', PropertyRequestStatus.pending)]), PropertyCardStatus.needsDag);
      expect(propertyStatus(_property('7'), [_request('7', PropertyRequestStatus.approved)]),
          PropertyCardStatus.approved);
    });
  });

  group('my land', () {
    late _MockRepo repo;
    setUp(() {
      repo = _MockRepo();
      when(repo.getPropertyRequests).thenAnswer((_) async => const []);
      when(repo.getProfile).thenAnswer((_) async => _profile(const []));
    });

    MyLandHubPage page({bool Function(String)? can}) => MyLandHubPage(can: can ?? (_) => true, repository: repo);

    testWidgets('says when the phone is offline', (tester) async {
      when(repo.getProfile).thenAnswer((_) async => throw const ApiException(type: ApiExceptionType.network));
      await _pump(tester, page());
      expect(find.text(apiErrorMessage(bn, const ApiException(type: ApiExceptionType.network))), findsOneWidget);
    });

    testWidgets('loads again after coming back from a new property request', (tester) async {
      await _pump(tester, page());
      await tester.tap(find.byKey(const Key('hubNewProperty')));
      await tester.pumpAndSettle();
      verify(repo.getPropertyRequests).called(1);
      GoRouter.of(tester.element(find.text('page:/property-requests/new'))).pop();
      await tester.pumpAndSettle();
      verify(repo.getPropertyRequests).called(1);
    });

    testWidgets('shows only the tiles the member may open and navigates', (tester) async {
      await _pump(tester, page(can: (p) => p == 'neighbour.view'));
      expect(find.text(bn.navAreaLand), findsOneWidget);
      expect(find.byKey(const Key('hubTile_/plot-map')), findsNothing);
      expect(find.byKey(const Key('hubNewProperty')), findsNothing);
      expect(find.text(bn.hubMyLandPropertiesTitle), findsNothing);
      verifyNever(repo.getProfile);

      await tester.tap(find.byKey(const Key('hubTile_/neighbours')));
      await tester.pumpAndSettle();
      expect(find.text('page:/neighbours'), findsOneWidget);
    });

    testWidgets('new property is a button and tiles explain themselves', (tester) async {
      await _pump(tester, page());
      expect(find.byKey(const Key('hubTile_/property-requests/new')), findsNothing);
      expect(find.text(bn.hubTileDescNeighbours), findsOneWidget);
      expect(find.text(bn.hubMyLandEmpty), findsOneWidget);
      await tester.tap(find.byKey(const Key('hubNewProperty')));
      await tester.pumpAndSettle();
      expect(find.text('page:/property-requests/new'), findsOneWidget);
    });

    testWidgets('a property card shows its facts, status and edit button', (tester) async {
      when(repo.getProfile).thenAnswer((_) async => _profile([_property('7')]));
      when(repo.getPropertyRequests).thenAnswer((_) async => [_request('7', PropertyRequestStatus.pending)]);
      await _pump(tester, page());
      expect(find.text('জমি'), findsOneWidget);
      expect(find.text(bn.hubMyLandStatusPending), findsOneWidget);
      expect(find.text('৪১২'), findsOneWidget);
      expect(find.text(bn.hubMyLandCoOwnersCount('৩')), findsOneWidget);
      await tester.tap(find.byKey(const Key('propertyEdit_7')));
      await tester.pumpAndSettle();
      expect(find.text('page:/property-requests/7/edit'), findsOneWidget);
    });

    testWidgets('the document list offers an upload only for missing papers', (tester) async {
      when(repo.getProfile).thenAnswer((_) async => _profile([
            _property('7', docs: const [
              MemberPropertyDoc(id: 'a', docType: 'খতিয়ান/পর্চা', filePath: 'uploads/a.pdf'),
              MemberPropertyDoc(id: 'b', docType: 'খাজনা/কর রশিদ'),
            ]),
          ]));
      await _pump(tester, page());
      expect(find.text(bn.hubMyLandDocUploaded), findsOneWidget);
      expect(find.text(bn.hubMyLandDocMissing), findsOneWidget);
      expect(find.byKey(const Key('docUpload_a')), findsNothing);
      await tester.tap(find.byKey(const Key('docUpload_b')));
      await tester.pumpAndSettle();
      expect(find.text('page:/property-requests/7/edit'), findsOneWidget);
    });

    testWidgets('unreadable requests never hide the cards', (tester) async {
      when(repo.getProfile).thenAnswer((_) async => _profile([_property('7')]));
      when(repo.getPropertyRequests).thenThrow(const ApiException(type: ApiExceptionType.server));
      await _pump(tester, page());
      expect(find.byKey(const Key('propertyEdit_7')), findsOneWidget);
    });

    testWidgets('a failed profile can be retried and the tiles stay', (tester) async {
      when(repo.getProfile).thenThrow(const ApiException(type: ApiExceptionType.network));
      await _pump(tester, page());
      expect(find.byKey(const Key('hubTile_/neighbours')), findsOneWidget);
      when(repo.getProfile).thenAnswer((_) async => _profile([_property('7')]));
      await tester.tap(find.text(bn.commonRetry));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('propertyEdit_7')), findsOneWidget);
    });
  });

  group('organisation', () {
    const contentPermissions = {'notice.view', 'event.view', 'profile.view_own'};
    tearDown(sl.reset);

    OrganisationHubPage page({List<Election> elections = const [], bool Function(String)? can}) =>
        OrganisationHubPage(can: can ?? (_) => true, loadElections: () async => elections);

    testWidgets('lists the content pages a member may read, with descriptions', (tester) async {
      var asked = 0;
      await _pump(tester, OrganisationHubPage(can: contentPermissions.contains, loadElections: () async {
        asked++;
        return const [];
      }));
      for (final r in ['/notices', '/events', '/resolution-book', '/fund-transparency', '/roadmap']) {
        expect(find.byKey(Key('hubTile_$r')), findsOneWidget, reason: r);
      }
      expect(find.text(bn.navAccounts), findsOneWidget);
      expect(find.text(bn.hubTileDescAccounts), findsOneWidget);
      expect(asked, 0, reason: 'no election permission, no election request');
      await tester.tap(find.byKey(const Key('hubTile_/notices')));
      await tester.pumpAndSettle();
      expect(find.text('page:/notices'), findsOneWidget);
    });

    testWidgets('hides notices, events and decisions from someone who may not read them', (tester) async {
      await _pump(tester, page(can: (_) => false));
      for (final r in ['/notices', '/events', '/resolution-book']) {
        expect(find.byKey(Key('hubTile_$r')), findsNothing, reason: r);
      }
    });

    testWidgets('petitions and amendments sit under "more"', (tester) async {
      await _pump(tester, page());
      final more = tester.getTopLeft(find.text(bn.hubMore)).dy;
      expect(tester.getTopLeft(find.byKey(const Key('hubTile_/petitions'))).dy, greaterThan(more));
      expect(tester.getTopLeft(find.byKey(const Key('hubTile_/notices'))).dy, lessThan(more));
      expect(find.text(bn.hubComplaintsHelp), findsOneWidget, reason: 'the complaints tile only');
    });

    testWidgets('merged entries: help tiles get their own heading', (tester) async {
      await useFlags({'nav_merged_entries': true});
      await _pump(tester, page());
      final heading = tester.getTopLeft(find.byKey(const Key('hubHelpHeading'))).dy;
      expect(tester.getTopLeft(find.byKey(const Key('hubTile_/emergency-help'))).dy, greaterThan(heading));
      expect(tester.getTopLeft(find.byKey(const Key('hubTile_/welfare-fund'))).dy, lessThan(heading));
    });

    testWidgets('a running election is announced with its next deadline', (tester) async {
      await _pump(tester, page(elections: [_election(1, 'confirmed'), _election(2, 'voting')]));
      expect(find.text(bn.hubElectionActive), findsOneWidget);
      expect(find.text('নির্বাচন 2'), findsOneWidget);
      expect(find.textContaining('৩১'), findsOneWidget);
      final elections = tester.getTopLeft(find.byKey(const Key('hubTile_/elections')));
      final notices = tester.getTopLeft(find.byKey(const Key('hubTile_/notices')));
      expect(elections.dx < notices.dx || elections.dy < notices.dy, isTrue, reason: 'elections come first');
      await tester.tap(find.text(bn.hubElectionViewDetails));
      await tester.pumpAndSettle();
      expect(find.text('page:/elections'), findsOneWidget);
    });

    testWidgets('while nominations are open their deadline is shown', (tester) async {
      await _pump(tester, page(elections: [_election(3, 'nominations_open')]));
      expect(find.textContaining('২০ '), findsOneWidget);
    });

    testWidgets('no banner without a running election or when the list fails', (tester) async {
      await _pump(tester, page(elections: [_election(1, 'confirmed')]));
      expect(find.text(bn.hubElectionActive), findsNothing);
      await _pump(tester, OrganisationHubPage(can: (_) => true, loadElections: () async => throw Exception('x')));
      expect(find.text(bn.hubElectionActive), findsNothing);
      expect(find.byKey(const Key('hubTile_/elections')), findsOneWidget);
    });
  });
}
