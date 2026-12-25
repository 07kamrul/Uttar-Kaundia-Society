import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/registers/domain/fund_controls_entities.dart';
import 'package:kaundia_app/features/registers/pages/fund_controls_page.dart';
import 'package:kaundia_app/features/registers/presentation/fund_strings.dart';
import 'package:kaundia_app/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';
import 'registers_fixtures.dart';

final _fs = FundStrings(lookupAppLocalizations(const Locale('bn')));

void main() {
  late MockFundRepo repo;
  late List<String> opened;

  setUpAll(registerRegisterFallbacks);

  setUp(() {
    repo = MockFundRepo();
    opened = [];
    stubFund(repo);
    when(repo.approvedMembers).thenAnswer((_) async => members);
    when(() => repo.createSignatory(any())).thenAnswer((_) async => signatory);
    when(() => repo.updateSignatory(any(), any())).thenAnswer((_) async => signatory);
    when(() => repo.deactivateSignatory(any(), any())).thenAnswer((_) async {});
  });

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, Finder field, String text) => tester.enterText(field, text);
  Finder input(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextFormField));

  Future<void> open(WidgetTester tester) async {
    await pumpBn(
      tester,
      FundControlsPage(
        repository: repo,
        permissions: const {'signatory.manage'},
        openFile: (_, name) async => opened.add(name),
      ),
    );
    await tester.tap(find.text(_fs.tab(FundSection.signatories)));
    await tester.pumpAndSettle();
  }

  Future<void> fillNew(WidgetTester tester, String last4) async {
    await tapKey(tester, 'signatoryAdd');
    await tapKey(tester, 'signatoryMember');
    await tester.tap(find.textContaining('করিম').last);
    await tester.pumpAndSettle();
    await type(tester, input('signatoryBank'), 'সোনালী ব্যাংক');
    await type(tester, input('signatoryBranch'), 'সাভার');
    await type(tester, input('signatoryAccountName'), 'সোসাইটি');
    await type(tester, input('signatoryLast4'), last4);
  }

  testWidgets('Bangla digits work for the account and the committee term', (tester) async {
    await open(tester);
    await fillNew(tester, '৪৩২১');
    await type(tester, find.widgetWithText(TextFormField, _fs.sgTermId), '৫');
    await tapKey(tester, 'signatorySave');
    final sent = verify(() => repo.createSignatory(captureAny())).captured.single as SignatoryInput;
    expect((sent.memberId, sent.accountNumberLast4, sent.committeeTermId), (10, '4321', 5));
    expect(find.byKey(const Key('signatorySave')), findsNothing);
  });

  testWidgets('a new signatory needs a member and exactly four digits', (tester) async {
    await open(tester);
    await tapKey(tester, 'signatoryAdd');
    await type(tester, input('signatoryLast4'), '12');
    await tapKey(tester, 'signatorySave');
    expect(find.text(_fs.sgMemberRequired), findsOneWidget);
    expect(find.text(_fs.sgLast4Invalid), findsOneWidget);
    verifyNever(() => repo.createSignatory(any()));
  });

  testWidgets('editing without digits keeps the stored account', (tester) async {
    await open(tester);
    await tapKey(tester, 'signatoryEdit_3');
    await type(tester, input('signatoryBranch'), 'মিরপুর');
    await tapKey(tester, 'signatorySave');
    final sent = verify(() => repo.updateSignatory(3, captureAny())).captured.single as SignatoryInput;
    expect((sent.branch, sent.accountNumberLast4), ('মিরপুর', ''));
  });

  testWidgets('a refused save keeps the form open and says so', (tester) async {
    when(() => repo.updateSignatory(any(), any())).thenThrow(serverError);
    await open(tester);
    await tapKey(tester, 'signatoryEdit_3');
    await tapKey(tester, 'signatorySave');
    expect(find.byKey(const Key('signatorySave')), findsOneWidget);
  });

  testWidgets('ending a mandate needs a reason', (tester) async {
    await open(tester);
    await tapKey(tester, 'signatoryDeactivate_3');
    await tapKey(tester, 'reasonConfirm');
    verifyNever(() => repo.deactivateSignatory(any(), any()));
    await tapKey(tester, 'signatoryDeactivate_3');
    await tester.enterText(find.byKey(const Key('reasonField')), 'মেয়াদ শেষ');
    await tapKey(tester, 'reasonConfirm');
    verify(() => repo.deactivateSignatory(3, 'মেয়াদ শেষ')).called(1);
  });

  testWidgets('the bank letter opens as a dated PDF', (tester) async {
    when(repo.bankLetter).thenAnswer((_) async => [1]);
    await open(tester);
    await tapKey(tester, 'bankLetter');
    expect(opened.single, matches(RegExp(r'^bank-signatories-\d{4}-\d{2}-\d{2}\.pdf$')));
  });
}
