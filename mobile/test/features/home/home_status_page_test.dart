import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/format/bn_format.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/home/home_status_page.dart';
import 'package:kaundia_app/features/member/data/member_repository.dart';
import 'package:kaundia_app/features/member/domain/member_entities.dart';
import 'package:kaundia_app/features/public_content/data/content_repository.dart';
import 'package:kaundia_app/features/public_content/domain/content_entities.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/payments_fixtures.dart';
import '../../support/pump_app.dart';

class _MockMember extends Mock implements MemberRepository {}

class _MockContent extends Mock implements ContentRepository {}

MemberProfile _profile({
  MemberStatus status = MemberStatus.approved,
  List<MemberProperty> properties = const [],
}) =>
    MemberProfile(
      memberId: '1',
      status: status.name,
      fullName: 'রহিম',
      fatherOrHusband: 'করিম',
      mother: 'আমিনা',
      dob: '1990-01-01',
      mobile: '+8801700000000',
      memberPhotoUrl: '',
      receiptPhotoUrl: '',
      properties: properties,
      nominees: const [],
    );

MemberProperty _property({String? cs, String? rs}) => MemberProperty(
      id: 'p1',
      propertyType: const ['land'],
      dagNoCs: cs,
      dagNoRs: rs,
      coOwners: const [],
      applicableDocs: const [],
    );

Notice _notice(String id, String title, String at, {String body = ''}) => Notice(
      id: id,
      title: title,
      body: body,
      categoryId: null,
      isPublished: true,
      isMembersOnly: false,
      publishAt: at,
      createdAt: at,
      updatedAt: at,
    );

EventItem _event(String id, String title, String start, {String? location}) => EventItem(
      id: id,
      title: title,
      description: null,
      location: location,
      categoryId: null,
      startAt: start,
      endAt: null,
      isPublished: true,
      isMembersOnly: false,
      createdAt: start,
      updatedAt: start,
    );

void main() {
  final bn = AppLocalizationsBn();
  late MockPaymentsRepository payments;
  late _MockMember member;
  late _MockContent content;

  setUpAll(registerPaymentFallbacks);

  setUp(() {
    payments = MockPaymentsRepository();
    member = _MockMember();
    content = _MockContent();
    when(() => payments.summary()).thenAnswer((_) async => sampleSummary());
    when(() => payments.legacySummary()).thenAnswer((_) async => sampleSummary(totalDue: 800));
    when(() => payments.submitInstallments(any())).thenAnswer((_) async {});
    when(() => member.getProfile()).thenAnswer((_) async => _profile(properties: [_property(cs: '12')]));
    when(() => content.listNotices()).thenAnswer((_) async => [
          _notice('1', 'পুরনো নোটিশ', '2026-01-01T10:00:00Z'),
          _notice('2', 'নতুন নোটিশ', '2026-09-01T10:00:00Z'),
        ]);
    when(() => content.listEvents()).thenAnswer((_) async => [
          _event('1', 'অতীতের সভা', '2020-01-01T10:00:00Z'),
          _event('2', 'দূরের অনুষ্ঠান', '2099-12-01T10:00:00Z'),
          _event('3', 'আগামী অনুষ্ঠান', '2099-02-01T10:00:00Z'),
        ]);
  });

  late List<String> visited;
  late int idCards;

  Future<void> open(WidgetTester tester, {bool merged = true, bool seesMap = true, int hour = 9}) {
    visited = [];
    idCards = 0;
    return pumpBn(
      tester,
      HomeStatusPage(
        paymentsRepository: payments,
        memberRepository: member,
        contentRepository: content,
        mergedPayments: merged,
        can: (p) => p != 'boundary.view' || seesMap,
        now: () => DateTime(2026, 10, 1, hour),
        onOpen: visited.add,
        onIdCard: () => idCards++,
      ),
    );
  }

  String statusText(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('homeStatusText'))).data!;

  group('greeting', () {
    testWidgets('greets the member by name and shows the member id', (tester) async {
      await open(tester);
      expect(find.text('${bn.homeGreetingMorning}, রহিম'), findsOneWidget);
      expect(find.byKey(const Key('homeMemberId')), findsOneWidget);
    });

    testWidgets('changes at noon and at five', (tester) async {
      await open(tester, hour: 12);
      expect(find.textContaining(bn.homeGreetingAfternoon), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await open(tester, hour: 17);
      expect(find.textContaining(bn.homeGreetingEvening), findsOneWidget);
    });
  });

  group('next step', () {
    testWidgets('never says "all in order" when the profile could not be read', (tester) async {
      var calls = 0;
      when(() => member.getProfile()).thenAnswer((_) async {
        if (calls++ == 0) throw const ApiException(type: ApiExceptionType.network);
        return _profile(status: MemberStatus.pending);
      });
      await open(tester);
      expect(find.byKey(const Key('homeStatusText')), findsNothing);
      await tester.tap(find.byKey(const Key('homeRetry_status')));
      await tester.pumpAndSettle();
      expect(statusText(tester), bn.homeStatusPending);
    });

    testWidgets('never says "all in order" when the dues could not be read', (tester) async {
      when(() => payments.summary()).thenThrow(const ApiException(type: ApiExceptionType.network));
      await open(tester);
      expect(find.text(bn.homeStatusAllGood), findsNothing);
      expect(find.byKey(const Key('homeRetry_status')), findsOneWidget);
    });

    testWidgets('pending application: the office is verifying', (tester) async {
      when(() => member.getProfile()).thenAnswer((_) async => _profile(status: MemberStatus.pending));
      await open(tester);
      expect(statusText(tester), bn.homeStatusPending);
    });

    testWidgets('a property without any dag number: give the dag number at the office', (tester) async {
      when(() => member.getProfile()).thenAnswer((_) async => _profile(properties: [_property()]));
      await open(tester);
      expect(statusText(tester), bn.homeStatusNeedsDag);
    });

    testWidgets('dues are shown with the amount and a pay button', (tester) async {
      await open(tester);
      expect(statusText(tester), bn.homeStatusDues(taka(1500)));
      expect(find.byKey(const Key('homePayButton')), findsOneWidget);
    });

    testWidgets('all in order when there is nothing to do', (tester) async {
      when(() => payments.summary())
          .thenAnswer((_) async => sampleSummary(dues: const [], fees: const [], totalDue: 0, pendingCount: 0));
      await open(tester);
      expect(statusText(tester), bn.homeStatusAllGood);
      expect(find.byKey(const Key('homePayButton')), findsNothing);
    });

    testWidgets('pending beats needs-dag and dues (priority order)', (tester) async {
      when(() => member.getProfile())
          .thenAnswer((_) async => _profile(status: MemberStatus.pending, properties: [_property()]));
      await open(tester);
      expect(statusText(tester), bn.homeStatusPending);
    });

    testWidgets('with Batch 2 off the dues come from the installments endpoint', (tester) async {
      await open(tester, merged: false);
      expect(statusText(tester), bn.homeStatusDues(taka(800)));
      verifyNever(() => payments.summary());
    });
  });

  group('cards', () {
    testWidgets('dues show what is paid and lead to all payments', (tester) async {
      await open(tester);
      final card = find.byKey(const Key('homeDuesCard'));
      expect(find.descendant(of: card, matching: find.textContaining(taka(12000))), findsOneWidget);
      await tester.tap(find.text(bn.homeAllPayments));
      expect(visited, ['/payments']);
    });

    testWidgets('the old endpoint does not know what is paid, so nothing is claimed', (tester) async {
      await open(tester, merged: false);
      final card = find.byKey(const Key('homeDuesCard'));
      expect(find.descendant(of: card, matching: find.textContaining(bn.mpayPaid)), findsNothing);
    });

    testWidgets('the notice shows its date and a plain excerpt', (tester) async {
      when(() => content.listNotices()).thenAnswer((_) async => [
            _notice('2', 'নতুন নোটিশ', '2026-09-01T10:00:00Z', body: '<p>সভা   হবে</p>\n<b>শুক্রবার</b>'),
          ]);
      await open(tester);
      expect(find.text('সভা হবে শুক্রবার'), findsOneWidget);
      expect(find.text(bnDate(DateTime(2026, 9, 1))), findsOneWidget);
      await tester.tap(find.text(bn.homeDetails));
      expect(visited, ['/notices/2']);
    });

    testWidgets('the event shows when and where', (tester) async {
      when(() => content.listEvents())
          .thenAnswer((_) async => [_event('3', 'আগামী অনুষ্ঠান', '2099-02-01T10:00:00', location: 'সোসাইটি মাঠ')]);
      await open(tester);
      expect(find.textContaining('সোসাইটি মাঠ'), findsOneWidget);
      expect(find.textContaining('১০:০০'), findsOneWidget);
      await tester.tap(find.text('আগামী অনুষ্ঠান'));
      expect(visited, ['/events/3']);
    });
  });

  group('cards load on their own', () {
    testWidgets('latest notice and next upcoming event', (tester) async {
      await open(tester);
      expect(find.text(bn.homeLatestNotice), findsOneWidget);
      expect(find.text('নতুন নোটিশ'), findsOneWidget);
      expect(find.text('পুরনো নোটিশ'), findsNothing);
      expect(find.text(bn.homeNextEvent), findsOneWidget);
      expect(find.text('আগামী অনুষ্ঠান'), findsOneWidget);
    });

    testWidgets('one failing card shows its own retry and leaves the rest intact', (tester) async {
      var calls = 0;
      when(() => content.listNotices()).thenAnswer((_) async {
        if (calls++ == 0) throw const ApiException(type: ApiExceptionType.network);
        return [_notice('2', 'নতুন নোটিশ', '2026-09-01T10:00:00Z')];
      });
      await open(tester);

      expect(find.text('আগামী অনুষ্ঠান'), findsOneWidget);
      expect(statusText(tester), bn.homeStatusDues(taka(1500)));
      final retry = find.byKey(const Key('homeRetry_notice'));
      expect(retry, findsOneWidget);

      await tester.tap(retry);
      await tester.pumpAndSettle();

      expect(find.text('নতুন নোটিশ'), findsOneWidget);
    });

    testWidgets('a slow profile does not send loaded cards back to loading', (tester) async {
      when(() => member.getProfile())
          .thenAnswer((_) => Future.delayed(const Duration(seconds: 2), () => _profile(properties: [_property(cs: '12')])));
      await open(tester);
      expect(find.byKey(const Key('homeDuesSkeleton')), findsNothing);
      expect(find.text('নতুন নোটিশ'), findsOneWidget);
      expect(statusText(tester), bn.homeStatusDues(taka(1500)));
    });

    testWidgets('shows skeletons while loading', (tester) async {
      when(() => payments.summary()).thenAnswer((_) => Future.delayed(const Duration(seconds: 5), sampleSummary));
      useTallViewport(tester);
      await tester.pumpWidget(appWith(HomeStatusPage(
        paymentsRepository: payments,
        memberRepository: member,
        contentRepository: content,
        mergedPayments: true,
        can: (_) => true,
      )));
      await tester.pump();
      expect(find.byKey(const Key('homeDuesSkeleton')), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
    });
  });

  group('grid and pay path', () {
    final tiles = find.byWidgetPredicate(
        (w) => w.key is ValueKey && (w.key as ValueKey).value.toString().startsWith('homeTile_'));

    testWidgets('the map tile is only there for members who may see the map', (tester) async {
      await open(tester, seesMap: false);
      expect(tiles, findsNWidgets(5));
      expect(find.byKey(const Key('homeTile_plot-map')), findsNothing);
    });

    testWidgets('the tiles open the same places as the web shortcuts', (tester) async {
      await open(tester);
      for (final name in ['land', 'plot-map', 'complaints', 'resolutions', 'id-card']) {
        await tester.tap(find.byKey(Key('homeTile_$name')));
      }
      expect(visited, ['/my-land', '/plot-map', '/complaints', '/resolution-book']);
      expect(idCards, 1);
    });

    testWidgets('two-by-three grid of big icon buttons, no tables', (tester) async {
      await open(tester);
      expect(tiles, findsNWidgets(6));
      expect(find.byType(Table), findsNothing);
      expect(find.byType(DataTable), findsNothing);
    });

    testWidgets('Home to submitted payment takes at most 4 taps', (tester) async {
      await open(tester);
      var taps = 0;
      Future<void> tap(Finder f) async {
        taps++;
        await tester.ensureVisible(f);
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tap(find.byKey(const Key('homePayButton'))); // 1: pay
      await tap(find.byKey(const Key('payNext'))); // 2: next (dues pre-ticked)
      await tester.enterText(find.byKey(const Key('payReferenceField')), 'TRX12345'); // typing, not a tap
      await tap(find.byKey(const Key('payMethod_bkash'))); // 3: method
      await tap(find.byKey(const Key('paySubmit'))); // 4: submit

      expect(taps, lessThanOrEqualTo(4));
      final sent = verify(() => payments.submitInstallments(captureAny())).captured.single;
      expect((sent as dynamic).installmentIds, ['41', '42']);
      expect((sent as dynamic).method, 'bkash');
      expect((sent as dynamic).transactionRef, 'TRX12345');
    });
  });
}
