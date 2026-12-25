import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/navigation/nav_items.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/core/router/app_router.dart';
import 'package:kaundia_app/features/governance/data/membership_repository.dart';
import 'package:kaundia_app/features/governance/domain/membership_entities.dart';
import 'package:kaundia_app/features/governance/pages/my_data_card.dart';
import 'package:kaundia_app/features/member/presentation/widgets/profile_links_card.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';
import 'membership_fixtures.dart';

class _MockRepo extends Mock implements MembershipRepository {}

const _error = ApiException(type: ApiExceptionType.server, statusCode: 500);
const _photo = MyDocument(kind: 'photo', label: 'member_photo', path: '/member/my-documents/photo/download');
const _nid = MyDocument(
    kind: 'nid', label: 'MA-2026-0004 NID', path: '/member/membership-applications/4/documents/nid/download');

const _ownership = MyDocument(
    kind: 'ownership',
    label: 'MA-2026-0004 ownership',
    path: '/member/membership-applications/4/documents/ownership/download');

void main() {
  final bn = AppLocalizationsBn();
  late _MockRepo repo;
  late List<(String, List<int>)> opened;

  setUpAll(() => registerFallbackValue(_photo));
  setUp(() {
    repo = _MockRepo();
    opened = [];
    when(repo.documents).thenAnswer((_) async => const [_photo, _nid]);
    when(repo.corrections).thenAnswer((_) async => [dataCorrectionFromApi(correctionJson())]);
    when(() => repo.requestCorrection(
        field: any(named: 'field'), value: any(named: 'value'), reason: any(named: 'reason'))).thenAnswer((_) async {});
  });

  Future<void> open(WidgetTester tester) => pumpBn(
        tester,
        SingleChildScrollView(
          child: MyDataCard(repository: repo, openFile: (bytes, name) async => opened.add((name, bytes))),
        ),
      );

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('correctionField')), 'mobile');
    await tester.enterText(find.byKey(const Key('correctionValue')), '01711111111');
    await tester.enterText(find.byKey(const Key('correctionReason')), 'নম্বর বদলেছে');
    await tester.tap(find.byKey(const Key('correctionSubmit')));
    await tester.pumpAndSettle();
  }

  testWidgets('shows my papers and earlier requests', (tester) async {
    await open(tester);
    expect(find.text(bn.myDataDocKindsPhoto), findsOneWidget);
    expect(find.text('MA-2026-0004 · ${bn.myDataDocKindsNid}'), findsOneWidget);
    expect(find.text('01712345678'), findsOneWidget);
    expect(find.text(bn.myDataStatusesPending), findsOneWidget);
  });

  testWidgets('an ownership paper has a readable name, not the server code', (tester) async {
    when(repo.documents).thenAnswer((_) async => const [_ownership]);
    await open(tester);
    expect(find.text('MA-2026-0004 · ${bn.myDataDocKindsOwnership}'), findsOneWidget);
  });

  testWidgets('a paper opens with an extension that matches its content', (tester) async {
    when(() => repo.downloadDocument(any())).thenAnswer((_) async => [0x25, 0x50, 0x44, 0x46, 0x2D]);
    await open(tester);
    await tester.tap(find.text(bn.myDataDocKindsPhoto));
    await tester.pumpAndSettle();
    expect(opened.single.$1, 'member_photo.pdf');
  });

  testWidgets('a failed download says so', (tester) async {
    when(() => repo.downloadDocument(any())).thenThrow(_error);
    await open(tester);
    await tester.tap(find.text(bn.myDataDocKindsPhoto));
    await tester.pumpAndSettle();
    expect(find.text(bn.myDataDownloadError), findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets('sends a correction request and clears the form', (tester) async {
    await open(tester);
    await fill(tester);
    verify(() => repo.requestCorrection(field: 'mobile', value: '01711111111', reason: 'নম্বর বদলেছে')).called(1);
    expect(find.text(bn.myDataSubmitSuccess), findsOneWidget);
    expect(find.text('নম্বর বদলেছে'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a failed request keeps the text', (tester) async {
    when(() => repo.requestCorrection(
        field: any(named: 'field'), value: any(named: 'value'), reason: any(named: 'reason'))).thenThrow(_error);
    await open(tester);
    await fill(tester);
    expect(find.text('নম্বর বদলেছে'), findsOneWidget);
    expect(find.text(bn.apiErrorServer), findsOneWidget);
  });

  testWidgets('papers that failed to load offer a retry, not "none"', (tester) async {
    when(repo.documents).thenThrow(_error);
    await open(tester);
    expect(find.text(bn.myDataNoDocuments), findsNothing);
    expect(find.text(bn.commonRetry), findsOneWidget);
    expect(find.byKey(const Key('correctionSubmit')), findsOneWidget);
  });

  testWidgets('an incomplete request is not sent', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('correctionSubmit')));
    await tester.pumpAndSettle();
    expect(find.text(bn.govFieldRequired), findsNWidgets(3));
    verifyNever(() => repo.requestCorrection(
        field: any(named: 'field'), value: any(named: 'value'), reason: any(named: 'reason')));
  });

  group('profile links', () {
    Future<List<String>> openLinks(WidgetTester tester, bool Function(String) can, {bool isMember = true}) async {
      final visited = <String>[];
      await pumpBn(
        tester,
        ProfileLinksCard(can: can, isMember: isMember, onOpen: visited.add, onLogout: () => visited.add('logout')),
      );
      return visited;
    }

    testWidgets('a member reaches membership, password change and log out', (tester) async {
      final visited = await openLinks(tester, (p) => p == 'profile.view_own');
      await tester.tap(find.widgetWithText(ListTile, bn.navMyMembership));
      await tester.tap(find.text(bn.navChangePassword));
      await tester.tap(find.byKey(const Key('profileLogout')));
      expect(visited, ['/membership', '/change-password', 'logout']);
    });

    testWidgets('someone who is not a member has no membership link', (tester) async {
      await openLinks(tester, (_) => true, isMember: false);
      expect(find.text(bn.navMyMembership), findsNothing);
      expect(find.text(bn.navChangePassword), findsOneWidget);
    });
  });

  group('navigation', () {
    test('/membership belongs to the profile area and is a real route', () {
      expect(AppNav.areaForRoute('/membership'), NavArea.profile);
      final paths = <String>[];
      void walk(List<RouteBase> routes) {
        for (final r in routes) {
          if (r is GoRoute) paths.add(r.path);
          walk(r.routes);
        }
      }

      walk(buildRouter().configuration.routes);
      expect(paths, contains('/membership'));
    });

    test('only members who may see their profile get the menu entry', () {
      List<String> menu(LandingTier tier, bool Function(String) can) =>
          AppNav.visibleFor(landingTier: tier, can: can).map((i) => i.route).toList();
      expect(menu(LandingTier.member, (p) => p == 'profile.view_own'), contains('/membership'));
      expect(menu(LandingTier.member, (_) => false), isNot(contains('/membership')));
      expect(menu(LandingTier.management, (_) => true), isNot(contains('/membership')));
    });
  });
}
