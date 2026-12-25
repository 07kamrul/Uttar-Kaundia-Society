import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/format/bn_format.dart';
import 'package:kaundia_app/features/management/domain/finance_entities.dart';
import 'package:kaundia_app/features/management/pages/society_costs_page.dart';
import 'package:kaundia_app/features/management/presentation/society_costs_csv.dart';
import 'package:kaundia_app/features/management/presentation/widgets/management_page_kit.dart';

import 'package:kaundia_app/shared/widgets/widgets.dart';

import '../../../support/json_api.dart';

const _share = {
  'id': 21,
  'cost_split_id': 5,
  'member_id': 8,
  'member_name': 'রহিম',
  'amount_due': 500,
  'amount_paid': 200,
  'status': 'partial',
};
const _cost = {
  'id': 7,
  'title': 'রাস্তার বাতি',
  'description': 'দশটি বাতি',
  'category_id': 3,
  'category_label': 'বিদ্যুৎ',
  'total_amount': 1500,
  'incurred_date': '2026-06-30',
  'payment_source': 'member_billed',
  'notes': null,
  'created_at': '2026-06-30T06:00:00Z',
  'updated_at': '2026-06-30T06:00:00Z',
  'split': {
    'id': 5,
    'society_cost_id': 7,
    'split_method': 'equal',
    'created_at': '2026-06-30T06:00:00Z',
    'shares': [_share],
  },
};

/// Picks the same file every time.
class _Picker extends FilePicker {
  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      FilePickerResult([PlatformFile(name: 'gone.pdf', size: 3, path: '/no/such/gone.pdf')]);
}

void main() {
  late JsonApi api;
  setUp(() => api = JsonApi({
        '/admin/society-costs': const [_cost],
        '/admin/society-costs/summary': const {
          'total_amount': 1500,
          'society_fund_total': 0,
          'member_billed_total': 1500,
          'outstanding_total': 300,
          'collected_total': 200,
          'by_category': <dynamic>[],
        },
        '/admin/config-lists': const [
          {'id': 3, 'category': 'cost_category', 'value': 'e', 'label': 'বিদ্যুৎ', 'sort_order': 1, 'is_active': 1},
        ],
      }, writeAnswers: const {
        '/admin/society-costs': _cost,
        '/admin/society-costs/7': _cost,
        '/admin/society-costs/7/split': [
          {'member_id': 8, 'member_name': 'রহিম', 'amount_due': 1500},
        ],
        '/admin/cost-split-shares/21': _share,
      }));
  Future<void> open(WidgetTester tester) => pumpPage(tester, const SocietyCostsPage(), api);
  final sheet = find.byType(FormSheet);
  Finder inSheet(String text) => find.descendant(of: sheet, matching: find.text(text));

  testWidgets('a cost shows its totals, date and number of shares in Bangla', (tester) async {
    await open(tester);
    expect(find.text(taka(1500)), findsWidgets);
    expect(find.text('৩০ জুন ২০২৬'), findsOneWidget);
    expect(find.text('${bnTexts.adminSocietyCostsSplitMethodEqual} (১)'), findsOneWidget);
  });

  testWidgets('the listed costs can be exported as a spreadsheet', (tester) async {
    (List<int>, String)? saved;
    await pumpPage(tester, SocietyCostsPage(openFile: (bytes, name) async => saved = (bytes, name)), api);
    await tapOn(tester, find.text(bnTexts.adminSocietyCostsExportCsv));
    expect(saved!.$2, matches(r'^society-costs-\d{4}-\d{2}-\d{2}\.csv$'));
    expect(saved!.$1.take(3), [0xEF, 0xBB, 0xBF], reason: 'Excel needs the mark to read Bangla');
    final lines = utf8.decode(saved!.$1.skip(3).toList()).split('\n');
    expect(lines, hasLength(2));
    expect(lines.first, startsWith('"${bnTexts.adminSocietyCostsTableTitle}","${bnTexts.adminSocietyCostsTableCategory}"'));
    expect(
        lines.last,
        '"রাস্তার বাতি","বিদ্যুৎ","1500.00","2026-06-30","${bnTexts.adminSocietyCostsSourceMemberBilled}",'
        '"${bnTexts.adminSocietyCostsSplitMethodEqual} (1)"');
  });

  test('a spreadsheet cell cannot run as a formula or break its row', () {
    const cost = SocietyCost(
        id: 1, title: '=1+1 "x", y', totalAmount: 5, incurredDate: '2026-01-02',
        paymentSource: CostPaymentSource.societyFund, createdAt: '', updatedAt: '');
    expect(societyCostsCsv(bnTexts, const [cost]).split('\n').last,
        '"\'=1+1 ""x"", y","","5.00","2026-01-02","${bnTexts.adminSocietyCostsSourceSocietyFund}","${bnTexts.adminSocietyCostsNotBilled}"');
  });

  testWidgets('a missing title is named inside the form', (tester) async {
    await open(tester);
    await tapOn(tester, find.text(bnTexts.adminSocietyCostsCreate));
    await tapOn(tester, find.text(bnTexts.commonSave));
    expect(inSheet(bnTexts.adminSocietyCostsErrorsTitleRequired), findsOneWidget);
    expect(api.writes, isEmpty);
  });

  testWidgets('a new cost takes Bangla digits', (tester) async {
    await open(tester);
    await tapOn(tester, find.text(bnTexts.adminSocietyCostsCreate));
    await tester.enterText(find.widgetWithText(TextField, bnTexts.adminSocietyCostsFormTitle), 'ড্রেন');
    await tester.enterText(find.widgetWithText(TextField, bnTexts.adminSocietyCostsFormAmount), '১২০০.৫');
    await tapOn(tester, find.text(bnTexts.commonSave));
    expect(api.writes.single.$2, '/admin/society-costs');
    expect(api.writes.single.$3, containsPair('total_amount', 1200.5));
    expect(sheet, findsNothing);
  });

  testWidgets('a failed save says so inside the open form', (tester) async {
    api.failWrites = true;
    await open(tester);
    await tapOn(tester, find.text('রাস্তার বাতি'));
    await tapOn(tester, find.text(bnTexts.commonEdit));
    await tapOn(tester, find.text(bnTexts.commonSave));
    expect(inSheet(bnTexts.adminSocietyCostsErrorsSaveFailed), findsOneWidget);
  });

  testWidgets('a cost whose receipt fails is saved once and says what is missing', (tester) async {
    FilePicker.platform = _Picker();
    await open(tester);
    await tapOn(tester, find.text(bnTexts.adminSocietyCostsCreate));
    await tester.enterText(find.widgetWithText(TextField, bnTexts.adminSocietyCostsFormTitle), 'ড্রেন');
    await tester.enterText(find.widgetWithText(TextField, bnTexts.adminSocietyCostsFormAmount), '900');
    await tapOn(tester, find.text(bnTexts.adminSocietyCostsFormReceipt));
    await tester.tap(find.text(bnTexts.commonSave));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(sheet, findsNothing, reason: 'saving again would create the cost twice');
    expect(api.writes.where((w) => w.$1 == 'POST'), hasLength(1));
    expect(find.text(bnTexts.adminSocietyCostsErrorsReceiptUploadFailed), findsOneWidget);
  });

  testWidgets('a payment is added to what was paid before', (tester) async {
    await open(tester);
    await tapOn(tester, find.text('রাস্তার বাতি'));
    await tapOn(tester, find.byTooltip(bnTexts.adminSocietyCostsRecordPayment));
    await tester.enterText(find.widgetWithText(TextField, bnTexts.adminSocietyCostsPaymentAmount), '১০০');
    await tapOn(tester, find.descendant(of: sheet, matching: find.widgetWithText(AppButton, bnTexts.adminSocietyCostsRecordPayment)));
    expect(api.writes.single.$2, '/admin/cost-split-shares/21');
    expect(api.writes.single.$3, containsPair('amount_paid', 300));
  });

  testWidgets('a split is previewed before it is saved', (tester) async {
    await open(tester);
    await tapOn(tester, find.text('রাস্তার বাতি'));
    await tapOn(tester, find.text(bnTexts.adminSocietyCostsSplitAction));
    expect(inSheet('রহিম'), findsOneWidget);
    expect(inSheet(taka(1500)), findsOneWidget);
    expect(find.textContaining('৳৳'), findsNothing);
    expect(api.writes.every((w) => (w.$3! as Map)['dry_run'] == true), isTrue);
    await tapOn(tester, find.widgetWithText(ChoiceChip, bnTexts.adminSocietyCostsSplitMethodManual));
    expect(find.descendant(of: sheet, matching: find.byType(TextFormField)), findsOneWidget);
  });

  testWidgets('delete asks first', (tester) async {
    await open(tester);
    await tapOn(tester, find.text('রাস্তার বাতি'));
    await tapOn(tester, find.text(bnTexts.commonDelete));
    expect(api.writes, isEmpty);
    await tapOn(tester, find.text(bnTexts.commonDelete).last);
    expect(api.writes.single.$1, 'DELETE');
  });
}
