import 'package:dio/dio.dart' show MultipartFile;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/registers/domain/fund_controls_entities.dart';
import 'package:kaundia_app/features/registers/pages/fund_audit_section.dart';
import 'package:kaundia_app/features/registers/pages/fund_controls_page.dart';
import 'package:kaundia_app/features/registers/presentation/fund_strings.dart';
import 'package:kaundia_app/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';
import 'registers_fixtures.dart';

final _fs = FundStrings(lookupAppLocalizations(const Locale('bn')));

const _pdf = [0x25, 0x50, 0x44, 0x46, 0x2D];
const _png = [0x89, 0x50, 0x4E, 0x47, 0x0D];

void main() {
  late MockFundRepo repo;
  late List<String> opened;

  setUpAll(() {
    registerRegisterFallbacks();
    registerFallbackValue(MultipartFile.fromBytes(const []));
  });

  setUp(() {
    repo = MockFundRepo();
    opened = [];
    stubFund(repo);
  });

  Future<void> open(WidgetTester tester, {PickedAuditFile? picked}) async {
    await pumpBn(
      tester,
      FundControlsPage(
        repository: repo,
        permissions: const {'audit_report.manage'},
        openFile: (_, name) async => opened.add(name),
        pickFile: () async => picked,
      ),
    );
    final tab = find.text(_fs.tab(FundSection.audit));
    await tester.ensureVisible(tab);
    await tester.pumpAndSettle();
    await tester.tap(tab);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Finder input(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextFormField));

  group('downloaded audit report', () {
    for (final (kind, bytes, name) in [
      ('a PDF', _pdf, 'audit-report-2025-26.pdf'),
      ('a scanned picture', _png, 'audit-report-2025-26.png'),
    ]) {
      testWidgets('$kind is named by what it is', (tester) async {
        when(() => repo.auditFile(5)).thenAnswer((_) async => bytes);
        await open(tester);
        await tapKey(tester, 'auditDownload_5');
        expect(opened, [name]);
      });
    }

    testWidgets('a failed download opens nothing and says so', (tester) async {
      when(() => repo.auditFile(5)).thenThrow(serverError);
      await open(tester);
      await tester.tap(find.byKey(const Key('auditDownload_5')));
      await tester.pump();
      await tester.pump();
      expect(opened, isEmpty);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  testWidgets('the upload waits for a file, a year and a date', (tester) async {
    final file = MultipartFile.fromBytes(_pdf, filename: 'audit.pdf');
    when(() => repo.uploadAuditReport(
        file: any(named: 'file'),
        fiscalYear: any(named: 'fiscalYear'),
        reportDate: any(named: 'reportDate'),
        summaryText: any(named: 'summaryText'))).thenAnswer((_) async => report);
    await open(tester, picked: PickedAuditFile(file: file, name: 'audit.pdf'));

    await tapKey(tester, 'auditPick');
    expect(find.text('audit.pdf'), findsOneWidget);
    await tapKey(tester, 'auditUpload');
    verifyNever(() => repo.uploadAuditReport(
        file: any(named: 'file'),
        fiscalYear: any(named: 'fiscalYear'),
        reportDate: any(named: 'reportDate'),
        summaryText: any(named: 'summaryText')));

    await tester.enterText(input('auditFy'), '2025-26');
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text(MaterialLocalizations.of(tester.element(find.byType(DatePickerDialog))).okButtonLabel));
    await tester.pumpAndSettle();
    await tapKey(tester, 'auditUpload');

    final sent = verify(() => repo.uploadAuditReport(
        file: file,
        fiscalYear: '2025-26',
        reportDate: captureAny(named: 'reportDate'),
        summaryText: any(named: 'summaryText'))).captured.single as String;
    expect(sent, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
    expect(find.text('audit.pdf'), findsNothing, reason: 'ready for the next report');
  });

  testWidgets('choosing no file leaves the upload closed', (tester) async {
    await open(tester);
    await tapKey(tester, 'auditPick');
    expect(find.text(_fs.auFile), findsOneWidget);
  });

  testWidgets('the summary can be written, and a cancelled one is not saved', (tester) async {
    when(() => repo.updateAuditSummary(any(), any())).thenAnswer((_) async => report);
    await open(tester);
    expect(find.text(_fs.auNoSummary), findsOneWidget);
    await tapKey(tester, 'summaryEditStart_5');
    await tester.enterText(input('summaryEdit_5'), 'ভুল লেখা');
    await tester.tap(find.text(_fs.cancel));
    await tester.pumpAndSettle();
    verifyNever(() => repo.updateAuditSummary(any(), any()));

    await tapKey(tester, 'summaryEditStart_5');
    await tester.enterText(input('summaryEdit_5'), 'সব হিসাব মিলেছে');
    await tapKey(tester, 'summarySave_5');
    verify(() => repo.updateAuditSummary(5, 'সব হিসাব মিলেছে')).called(1);
    expect(find.byKey(const Key('summaryEdit_5')), findsNothing);
  });

  testWidgets('a summary that could not be saved stays open', (tester) async {
    when(() => repo.updateAuditSummary(any(), any())).thenThrow(serverError);
    await open(tester);
    await tapKey(tester, 'summaryEditStart_5');
    await tester.enterText(input('summaryEdit_5'), 'সব হিসাব মিলেছে');
    await tapKey(tester, 'summarySave_5');
    expect(find.text('সব হিসাব মিলেছে'), findsOneWidget);
  });

  testWidgets('publishing sends the report to the members', (tester) async {
    when(() => repo.publishAuditReport(any())).thenAnswer((_) async => report);
    await open(tester);
    await tapKey(tester, 'auditPublish_5');
    verify(() => repo.publishAuditReport(5)).called(1);
  });

  testWidgets('no reports yet says so', (tester) async {
    when(repo.auditReports).thenAnswer((_) async => const []);
    await open(tester);
    expect(find.text(_fs.auEmpty), findsOneWidget);
  });
}
