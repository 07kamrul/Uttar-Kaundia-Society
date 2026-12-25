import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/auth/session.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/domain/admin_mappers.dart';
import 'package:kaundia_app/features/management/domain/member_list_view.dart';
import 'package:kaundia_app/features/management/pages/installments_management_page.dart';
import 'package:kaundia_app/features/management/pages/member_detail_page.dart';
import 'package:kaundia_app/features/management/pages/members_list_page.dart';
import 'package:kaundia_app/l10n/app_localizations.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockRepo extends Mock implements AdminRepository {}

Member _member(int id, {SubmissionStatus status = SubmissionStatus.approved, int due = 0}) => Member(
      id: '$id',
      memberId: 'UK-$id',
      status: status,
      fullName: 'সদস্য $id',
      mobile: '01712345678',
      dueInstallments: due,
    );

final _members = [
  for (var i = 1; i <= 23; i++) _member(i, due: i.isEven ? 3 : 0),
  _member(24, status: SubmissionStatus.pending, due: 5),
];

Map<String, dynamic> _profile({String status = 'approved', String? reason}) => {
      'id': 7,
      'member_id': 'UK-7',
      'status': status,
      'full_name': 'রহিম উদ্দিন',
      'mobile': '01712345678',
      'created_at': '2025-03-04T00:00:00Z',
      'updated_at': '2025-06-07T00:00:00Z',
      'reviewed_at': '2025-03-10T00:00:00Z',
      'reviewed_by_name': 'সভাপতি সাহেব',
      'rejection_reason': reason,
      'dob': '1980-01-02',
      'admission_fee': '1000',
      'subscription': '500',
      'receipt_no': 'R1',
      'payment_method': 'নগদ',
      'receipt_photo_path': 'receipts/r.jpg',
      'properties': [
        {
          'id': 1,
          'property_type': ['জমি'],
          'dag_no_cs': '412',
          'dag_no_rs': '55',
          'applicable_docs': <dynamic>[],
        },
      ],
      'nominees': <dynamic>[],
      'fee_summary': {'due_count': 2, 'paid_count': 4, 'due_total': 1000, 'paid_total': 2000},
      'installments': [
        {'id': 1, 'year': 2025, 'month': 4, 'amount': 500, 'status': 'paid', 'paid_at': '2025-04-09T00:00:00Z'},
      ],
      'picnic_payments': <dynamic>[],
      'audit_trail': <dynamic>[],
    };

void main() {
  final bn = AppLocalizationsBn();
  late _MockRepo repo;

  void signIn(Set<String> permissions) {
    sl.registerSingleton<SessionManager>(
        SessionManager()..set(Session(accessToken: 't', role: 'admin', permissions: permissions)));
  }

  setUp(() async {
    repo = _MockRepo();
    await sl.reset();
    addTearDown(sl.reset);
    when(() => repo.listMembers(search: any(named: 'search'))).thenAnswer((_) async => _members);
    when(() => repo.listMembers()).thenAnswer((_) async => _members);
    when(() => repo.getMemberInstallments(any())).thenAnswer((_) async => const []);
  });

  group('MemberListView', () {
    test('filters by status, and dues only count for approved members', () {
      expect(MemberListView(members: _members, status: SubmissionStatus.pending).filtered, hasLength(1));
      expect(MemberListView(members: _members, dueOnly: true).filtered, hasLength(11));
    });

    test('shows twenty a page and says which', () {
      final second = MemberListView(members: _members, page: 2);

      expect(second.pageCount, 2);
      expect(second.rows.map((m) => m.id), ['21', '22', '23', '24']);
      expect((second.rangeStart, second.rangeEnd), (21, 24));
    });

    test('falls back to the last page when the list got shorter', () {
      final view = MemberListView(members: _members.take(5).toList(), page: 4);

      expect(view.page, 1);
      expect(view.rows, hasLength(5));
    });

    test('an empty list has one empty page', () {
      const view = MemberListView(members: []);

      expect((view.pageCount, view.rangeStart, view.rangeEnd), (1, 0, 0));
    });
  });

  group('members list', () {
    Future<void> open(WidgetTester tester) async {
      signIn({'member.manage'});
      await pumpBn(tester, MembersListPage(repository: repo, searchEnabled: false));
      useTallViewport(tester, width: 400, height: 9000);
      await tester.pumpAndSettle();
    }

    testWidgets('total, dues text and paging in Bangla digits', (tester) async {
      await open(tester);

      expect(find.text(bn.adminMembersListTotal('২৪')), findsOneWidget);
      expect(find.text(bn.adminMembersListDueMonths('৩')), findsNWidgets(10));
      expect(find.text(bn.adminMembersListPaginationRange('১', '২০', '২৪')), findsOneWidget);
      expect(find.text('সদস্য 21'), findsNothing);

      await tester.tap(find.byTooltip(bn.commonNextPage));
      await tester.pumpAndSettle();
      expect(find.text('সদস্য 21'), findsOneWidget);
      expect(find.text(bn.adminMembersListPaginationRange('২১', '২৪', '২৪')), findsOneWidget);
    });

    testWidgets('a filter starts at page one again', (tester) async {
      await open(tester);
      await tester.tap(find.byTooltip(bn.commonNextPage));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('membersDueOnly')));
      await tester.pumpAndSettle();
      expect(find.text(bn.adminMembersListPaginationRange('১', '১১', '১১')), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, bn.adminStatusLabelsPending));
      await tester.pumpAndSettle();
      expect(find.text(bn.adminMembersListNoMembers), findsOneWidget);
    });
  });

  group('dues of one member', () {
    testWidgets('opens at the member asked for', (tester) async {
      signIn({'member.manage'});
      await pumpBn(tester, InstallmentsManagementPage(repository: repo, memberId: '5'));
      await tester.pumpAndSettle();

      verify(() => repo.getMemberInstallments('5')).called(1);
      verifyNever(() => repo.getMemberInstallments('1'));
    });

    testWidgets('the year of a month is in Bangla digits', (tester) async {
      when(() => repo.getMemberInstallments('5')).thenAnswer(
          (_) async => const [Installment(id: '1', year: 2026, month: 1, amount: 100, status: 'due')]);
      signIn({'member.manage'});
      await pumpBn(tester, InstallmentsManagementPage(repository: repo, memberId: '5'));
      await tester.pumpAndSettle();

      expect(find.textContaining('২০২৬'), findsWidgets);
      expect(find.textContaining('2026'), findsNothing);
    });

    testWidgets('an unknown member falls back to the first', (tester) async {
      signIn({'member.manage'});
      await pumpBn(tester, InstallmentsManagementPage(repository: repo, memberId: '999'));
      await tester.pumpAndSettle();

      verify(() => repo.getMemberInstallments('1')).called(1);
    });
  });

  group('member record', () {
    Future<List<Uri>> open(WidgetTester tester, Map<String, dynamic> json, Set<String> permissions) async {
      signIn(permissions);
      final opened = <Uri>[];
      useTallViewport(tester, width: 400, height: 6000);
      when(() => repo.getMemberProfile(any())).thenAnswer((_) async => json.toProfileEntity());
      final router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, __) => Scaffold(body: MemberDetailPage(id: '7', repository: repo))),
        GoRoute(
          path: '/installments-management',
          builder: (_, s) {
            opened.add(s.uri);
            return const SizedBox();
          },
        ),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(
        routerConfig: router,
        locale: const Locale('bn'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ));
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('dates are readable; reviewer, dag, monthly fee and papers are shown', (tester) async {
      await open(tester, _profile(), {'manage_finance'});

      expect(find.textContaining('2025-'), findsNothing);
      expect(find.textContaining('1980-'), findsNothing);
      expect(find.text('সভাপতি সাহেব'), findsOneWidget);
      expect(find.text('412 / 55'), findsOneWidget);
      expect(find.text(bn.adminMemberDetailFMonthly), findsOneWidget);
      expect(find.text(bn.adminMemberDetailSectionsDocuments), findsOneWidget);
      expect(find.text(bn.adminMemberDetailReceiptPhoto), findsOneWidget);
      expect(find.text(bn.adminMemberDetailFRejectionReason), findsNothing);
    });

    testWidgets('the dues button opens this member', (tester) async {
      final opened = await open(tester, _profile(), {'manage_finance'});

      await tester.tap(find.text(bn.adminMemberDetailOpenInstallments));
      await tester.pumpAndSettle();
      expect(opened.last.toString(), '/installments-management?memberId=7');
    });

    testWidgets('no dues button without finance rights or for a rejected applicant', (tester) async {
      await open(tester, _profile(), {});
      expect(find.text(bn.adminMemberDetailOpenInstallments), findsNothing);
    });

    testWidgets('a rejected record says why and has no dues', (tester) async {
      await open(tester, _profile(status: 'rejected', reason: 'কাগজ নেই'), {'manage_finance'});

      expect(find.text('কাগজ নেই'), findsOneWidget);
      expect(find.text(bn.adminMemberDetailOpenInstallments), findsNothing);
      expect(find.text(bn.adminMemberDetailFullyPaid), findsNothing);
      expect(find.textContaining(bn.adminMemberDetailMonthsOverdue), findsNothing);
    });
  });
}
