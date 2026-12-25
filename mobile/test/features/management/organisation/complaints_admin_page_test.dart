import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/governance/data/governance_mappers.dart';
import 'package:kaundia_app/features/governance/domain/governance_entities.dart';
import 'package:kaundia_app/features/management/data/complaints_admin_repository.dart';
import 'package:kaundia_app/features/management/pages/complaints_admin_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/narrow.dart';
import '../../../support/pump_app.dart';
import 'complaint_fixtures.dart';

class _MockRepo extends Mock implements ComplaintsAdminRepository {}

const _server = ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'Traceback secret');
ApiException _status(int code) => ApiException(type: ApiExceptionType.server, statusCode: code, message: 'raw');
const _at = '2026-10-02T04:00:00Z';

void main() {
  final bn = AppLocalizationsBn();
  late _MockRepo repo;
  final opened = <String>[];

  setUp(() {
    opened.clear();
    repo = _MockRepo();
    when(repo.complaints).thenAnswer((_) async => [
          complaintFromApi(complaintJson(ackState: 'overdue')),
          complaintFromApi(complaintJson(id: 8, status: 'resolved', acknowledgedAt: _at, resolution: 'মিটেছে')),
          complaintFromApi(complaintJson(id: 9, status: 'closed', acknowledgedAt: _at)),
        ]);
    when(repo.categories).thenAnswer((_) async => const [ComplaintCategory(key: 'service', label: 'সেবা সংক্রান্ত')]);
    when(() => repo.acknowledge(any())).thenAnswer((_) async {});
    when(() => repo.assign(any(), any())).thenAnswer((_) async {});
    when(() => repo.sendUpdate(any(), any())).thenAnswer((_) async {});
    when(() => repo.resolve(any(), any())).thenAnswer((_) async {});
    when(() => repo.close(any())).thenAnswer((_) async {});
    when(() => repo.letter(any())).thenAnswer((_) async => [1]);
    when(() => repo.evidence(any())).thenAnswer((_) async => [0x25, 0x50, 0x44, 0x46]);
  });

  Widget page({Set<String> permissions = const {'complaint.manage', 'complaint.investigate'}}) => ComplaintsAdminPage(
      repository: repo, permissions: permissions, openFile: (_, name) async => opened.add(name));

  Future<void> press(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Finder button(String key) => find.byKey(Key(key));
  Finder inDialog(Type dialog, String text) =>
      find.descendant(of: find.byType(dialog), matching: find.text(text)).last;

  testWidgets('shows who complains, the state and both deadlines', (tester) async {
    await pumpBn(tester, page());
    expect(find.text('রাস্তার বাতি 7'), findsOneWidget);
    expect(find.text('রহিম'), findsNWidgets(3));
    expect(find.text(bn.govSlaDays(bn.govSla_overdue, '২')), findsOneWidget);
    expect(find.text(bn.complaintsAdminOverdueNotice('১')), findsOneWidget);
    expect(find.text(bn.govComplaintStatus_resolved), findsOneWidget);
  });

  testWidgets('the filters count per status and narrow the list', (tester) async {
    await pumpBn(tester, page());
    expect(find.text('${bn.complaintsAdminFiltersAll} (৩)'), findsOneWidget);
    expect(find.text('${bn.complaintsAdminFiltersAcknowledged} (০)'), findsOneWidget);
    await press(tester, 'complaintFilter_resolved');
    expect(find.byKey(const Key('complaint_8')), findsOneWidget);
    expect(find.byKey(const Key('complaint_7')), findsNothing);
    await press(tester, 'complaintFilter_acknowledged');
    expect(find.text(bn.complaintsAdminEmpty), findsOneWidget);
  });

  testWidgets('the details show dates, the history and no machine text', (tester) async {
    await pumpBn(tester, page());
    await press(tester, 'complaintWork_7');
    expect(find.text('বাতি জ্বলে না'), findsOneWidget);
    expect(find.text('সেবা সংক্রান্ত'), findsOneWidget);
    expect(find.text('হাসান'), findsOneWidget);
    expect(find.textContaining('বিষয়ের নোট'), findsOneWidget);
    expect(find.textContaining('assigned_admin_id'), findsNothing);
    expect(find.textContaining('brand_new'), findsNothing);
    expect(find.textContaining(bn.govComplaintEventOther), findsOneWidget);
  });

  testWidgets('each state offers only what the server accepts', (tester) async {
    await pumpBn(tester, page());
    for (final id in [7, 8, 9]) {
      await press(tester, 'complaintWork_$id');
    }
    for (final (key, ids) in [
      ('complaintAcknowledge', [7]),
      ('complaintUpdate', [7]),
      ('complaintResolve', [7]),
      ('complaintClose', [8]),
    ]) {
      for (final id in [7, 8, 9]) {
        expect(button('${key}_$id'), ids.contains(id) ? findsOneWidget : findsNothing, reason: '$key $id');
      }
    }
  });

  testWidgets('updates need complaint.investigate, everything else complaint.manage', (tester) async {
    await pumpBn(tester, page(permissions: {'complaint.manage'}));
    await press(tester, 'complaintWork_7');
    expect(button('complaintUpdate_7'), findsNothing);
    expect(button('complaintResolve_7'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await pumpBn(tester, page(permissions: {'complaint.investigate'}));
    await press(tester, 'complaintWork_7');
    expect(button('complaintUpdate_7'), findsOneWidget);
    for (final key in ['Acknowledge', 'Resolve', 'Assign', 'Letter']) {
      expect(button('complaint${key}_7'), findsNothing, reason: key);
    }
  });

  testWidgets('acknowledging sends at once', (tester) async {
    await pumpBn(tester, page());
    await press(tester, 'complaintAcknowledge_7');
    verify(() => repo.acknowledge(7)).called(1);
    verify(repo.complaints).called(2);
  });

  testWidgets('assigning takes Bangla digits and explains both refusals', (tester) async {
    await pumpBn(tester, page());
    await press(tester, 'complaintWork_7');
    await press(tester, 'complaintAssign_7');
    expect(find.text(bn.govFieldRequired), findsOneWidget);

    for (final (code, text) in [
      (404, bn.complaintsAdminAssigneeNotFound),
      (409, bn.complaintsAdminAssigneeAccused),
    ]) {
      when(() => repo.assign(any(), any())).thenThrow(_status(code));
      await tester.enterText(button('complaintAssignee_7'), '১২');
      await press(tester, 'complaintAssign_7');
      expect(find.text(text), findsOneWidget, reason: '$code');
      expect(find.widgetWithText(TextFormField, '১২'), findsOneWidget, reason: 'the ID stays');
    }
    when(() => repo.assign(any(), any())).thenAnswer((_) async {});
    await press(tester, 'complaintAssign_7');
    verify(() => repo.assign(7, 12)).called(3);
    expect(find.widgetWithText(TextFormField, '১২'), findsNothing);
  });

  testWidgets('an update needs a text, and a failure keeps it', (tester) async {
    await pumpBn(tester, page());
    await press(tester, 'complaintWork_7');
    await press(tester, 'complaintUpdate_7');
    await tester.tap(inDialog(Dialog, bn.complaintsAdminSendUpdate));
    await tester.pumpAndSettle();
    expect(find.text(bn.govFieldRequired), findsOneWidget);
    verifyNever(() => repo.sendUpdate(any(), any()));

    when(() => repo.sendUpdate(any(), any())).thenThrow(_server);
    await tester.enterText(find.byType(TextField).last, ' দেখছি ');
    await tester.tap(inDialog(Dialog, bn.complaintsAdminSendUpdate));
    await tester.pumpAndSettle();
    expect(find.text(bn.apiErrorServer), findsOneWidget);
    expect(find.textContaining('Traceback'), findsNothing);
    expect(find.text(' দেখছি '), findsOneWidget);

    when(() => repo.sendUpdate(any(), any())).thenAnswer((_) async {});
    await tester.tap(inDialog(Dialog, bn.complaintsAdminSendUpdate));
    await tester.pumpAndSettle();
    verify(() => repo.sendUpdate(7, 'দেখছি')).called(2);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('resolving warns and sends the solution', (tester) async {
    await pumpBn(tester, page());
    await press(tester, 'complaintWork_7');
    await press(tester, 'complaintResolve_7');
    expect(find.text(bn.complaintsAdminResolveWarning), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'বাতি লাগানো হয়েছে');
    await tester.tap(inDialog(Dialog, bn.complaintsAdminResolve));
    await tester.pumpAndSettle();
    verify(() => repo.resolve(7, 'বাতি লাগানো হয়েছে')).called(1);
  });

  testWidgets('closing asks first; a failure is told at the complaint', (tester) async {
    await pumpBn(tester, page());
    await press(tester, 'complaintWork_8');
    await press(tester, 'complaintClose_8');
    expect(find.text(bn.complaintsAdminCloseWarning), findsOneWidget);
    await tester.tap(inDialog(AlertDialog, bn.commonCancel));
    await tester.pumpAndSettle();
    verifyNever(() => repo.close(any()));

    when(() => repo.close(any())).thenThrow(_status(409));
    await press(tester, 'complaintClose_8');
    await tester.tap(inDialog(AlertDialog, bn.complaintsAdminClose));
    await tester.pumpAndSettle();
    verify(() => repo.close(8)).called(1);
    expect(find.descendant(of: button('complaint_8'), matching: find.text(bn.apiErrorConflict)), findsOneWidget);
  });

  testWidgets('letter and evidence are saved under names a phone can open', (tester) async {
    when(repo.complaints).thenAnswer((_) async => [complaintFromApi(complaintJson(hasEvidence: true))]);
    await pumpBn(tester, page());
    await press(tester, 'complaintWork_7');
    await press(tester, 'complaintLetter_7');
    await press(tester, 'complaintEvidence_7');
    expect(opened, ['KRMF-AB-2026-0007.pdf', 'KRMF-AB-2026-0007-evidence.pdf']);
  });

  testWidgets('a list that cannot be read says why and can be retried', (tester) async {
    when(repo.complaints).thenThrow(_status(403));
    await pumpBn(tester, page());
    expect(find.text(bn.apiErrorForbidden), findsOneWidget);
    expect(find.text(bn.complaintsAdminEmpty), findsNothing);
    when(repo.complaints).thenAnswer((_) async => []);
    await tester.tap(find.text(bn.commonRetry));
    await tester.pumpAndSettle();
    expect(find.text(bn.complaintsAdminEmpty), findsOneWidget);
  });

  testWidgets('fits a 320dp phone with double-size text', (tester) async {
    await pumpNarrow(tester, page(), height: 12000);
    await press(tester, 'complaintWork_7');
    await press(tester, 'complaintWork_8');
    expect(tester.takeException(), isNull);
  });
}
