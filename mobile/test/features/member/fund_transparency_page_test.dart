import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/member/data/finance_repository.dart';
import 'package:kaundia_app/features/member/pages/fund_transparency_page.dart';
import 'package:kaundia_app/shared/charts/donut_chart.dart';
import 'package:kaundia_app/shared/charts/trend_chart.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockApi extends Mock implements ApiClient {}

Map<String, dynamic> _cat(int id, String name, num amount, num share) =>
    {'category_id': id, 'category': name, 'amount': amount, 'share': share};

Map<String, dynamic> _summary({int count = 2, List<dynamic>? series}) => {
      'totals': {'income': 1500, 'expense': 3000, 'net': -1500},
      'balance': 90000,
      'previous': {'income': 1000, 'expense': 2000, 'net': 500},
      'income_by_category': [_cat(1, 'চাঁদা', 1500, 100)],
      'expense_by_category': [_cat(2, 'রাস্তা', 2000, 66.7), _cat(3, 'বাতি', 1000, 33.3)],
      'previous_expense_by_category': [_cat(2, 'রাস্তা', 1000, 100)],
      'series': series ??
          [
            {'label': '2026-02', 'income': 1000, 'expense': 2000, 'net': -1000},
            {'label': '2026-03', 'income': 1500, 'expense': 3000, 'net': -1500},
          ],
      'granularity': 'month',
      'transaction_count': count,
      'last_updated': '2026-03-05T04:30:00Z',
      'period': {'date_from': '2026-03-01', 'date_to': '2026-03-31'},
    };

final _ledger = {
  'items': [
    {
      'id': 77,
      'txn_date': '2026-03-05',
      'type': 'expense',
      'category_id': 2,
      'category_label': 'রাস্তা',
      'amount': 2000,
      'description': 'ইট কেনা',
      'reference_no': 'V-12',
      'status': 'approved',
      'approved_by_name': 'রহিম',
      'reversal_of_id': 70,
      'created_at': '2026-03-05T04:30:00Z',
    },
  ],
  'total': 60,
  'totals': {'income': 111, 'expense': 2000, 'net': -1889},
};

const _reports = [
  {'id': 1, 'fiscal_year': '2024-25', 'report_date': '2025-07-01', 'has_file': false},
  {
    'id': 2,
    'fiscal_year': '2025-26',
    'report_date': '2026-07-01',
    'has_file': true,
    'summary_text': 'সব হিসাব মিলেছে',
    'published_notice_id': 5,
    'published_at': '2026-07-02T00:00:00Z',
  },
];

const _network = ApiException(type: ApiExceptionType.network);

void main() {
  late _MockApi api;
  late Map<String, dynamic> summary;
  late List<Map<String, dynamic>> ledgerQueries;
  final opened = <String>[];

  setUp(() {
    api = _MockApi();
    summary = _summary();
    ledgerQueries = [];
    opened.clear();
    when(() => api.getUri('/member/finance/summary', query: any(named: 'query')))
        .thenAnswer((_) async => summary);
    when(() => api.getUri('/member/finance/transactions', query: any(named: 'query')))
        .thenAnswer((i) async {
      ledgerQueries.add(i.namedArguments[#query] as Map<String, dynamic>);
      return _ledger;
    });
    when(() => api.getUri('/member/fund-controls/audit-reports')).thenAnswer((_) async => _reports);
  });

  Future<void> pump(WidgetTester tester, {double width = 420}) async {
    useTallViewport(tester, width: width, height: 6000);
    await tester.pumpWidget(appWith(FundTransparencyPage(
      repository: FinanceRepository(apiClient: api),
      openFile: (_, name) async => opened.add(name),
    )));
    await tester.pumpAndSettle();
  }

  testWidgets('shows totals, changes, warnings and both charts', (tester) async {
    await pump(tester);
    expect(find.text('শুধু দেখার জন্য — এখানে কিছু পরিবর্তন করা যায় না'), findsOneWidget);
    expect(find.text('▲ ৫০.০% আগের সময়ের তুলনায়'), findsNWidgets(2)); // income, expense
    expect(find.text('▼ ৪০০.০% আগের সময়ের তুলনায়'), findsOneWidget); // net
    expect(find.text('এই সময়ে রাস্তা খরচ গত সময়ের চেয়ে ১০০.০% বেশি'), findsOneWidget);
    expect(find.text('সবচেয়ে বেশি খরচ: রাস্তা, বাতি'), findsOneWidget);
    expect(find.textContaining('সর্বশেষ আপডেট'), findsOneWidget);
    expect(
      find.text('এই সময়ে আয় হয়েছে ১,৫০০.০০ টাকা, ব্যয় হয়েছে ৩,০০০.০০ টাকা, নিট জমা -১,৫০০.০০ টাকা।'),
      findsOneWidget,
    );
    expect(find.byType(TrendChart), findsOneWidget);
    expect(find.byType(DonutChart), findsOneWidget);
    expect(find.text('৬৬.৭%'), findsNWidgets(2)); // bar and donut legend
    expect(find.text('সর্বোচ্চ'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('one point is not enough for a trend', (tester) async {
    summary = _summary(series: const []);
    await pump(tester);
    expect(find.byType(TrendChart), findsNothing);
    expect(find.text('গ্রাফ দেখানোর মতো পর্যাপ্ত তথ্য এখনো নেই।'), findsOneWidget);
  });

  testWidgets('an entry opens to show its details', (tester) async {
    await pump(tester);
    expect(find.text('রহিম'), findsNothing);
    await tester.tap(find.text('ইট কেনা'));
    await tester.pumpAndSettle();
    expect(find.text('রহিম'), findsOneWidget);
    expect(find.text('V-12'), findsOneWidget);
    expect(find.text('#৭০'), findsOneWidget);
  });

  testWidgets('filtered totals and count come from the list', (tester) async {
    await pump(tester);
    expect(find.text('৳ ১১১.০০'), findsOneWidget);
    expect(find.text('মোট 60টি লেনদেন').evaluate().isNotEmpty ||
        find.text('মোট ৬০টি লেনদেন').evaluate().isNotEmpty, isTrue);
  });

  testWidgets('filters show as chips that can be removed one by one', (tester) async {
    await pump(tester);
    await tester.tap(find.text('আরও ফিল্টার'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('fundMin')), '৫০০');
    await tester.enterText(find.byKey(const Key('fundApprover')), 'রহিম');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(ledgerQueries.last, containsPair('min_amount', '500'));
    expect(ledgerQueries.last, containsPair('approved_by_name', 'রহিম'));

    await tester.tap(find.byKey(const Key('fundChip_min')));
    await tester.pumpAndSettle();
    expect(ledgerQueries.last.containsKey('min_amount'), isFalse);
    expect(ledgerQueries.last, containsPair('approved_by_name', 'রহিম'));

    await tester.tap(find.byKey(const Key('fundClearAll')));
    await tester.pumpAndSettle();
    expect(ledgerQueries.last.containsKey('approved_by_name'), isFalse);
    expect(ledgerQueries.last, containsPair('date_from', '2026-03-01'));
    expect(find.byKey(const Key('fundClearAll')), findsNothing);
  });

  testWidgets('type and category filters are sent', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('fundCategory')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('বাতি').last);
    await tester.pumpAndSettle();
    expect(ledgerQueries.last, containsPair('category_id', '3'));
    await tester.tap(find.byKey(const Key('fundType')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('আয়').last);
    await tester.pumpAndSettle();
    expect(ledgerQueries.last, containsPair('type', 'income'));
    expect(ledgerQueries.last, containsPair('category_id', '3'));
  });

  testWidgets('audit reports: newest first, file opens', (tester) async {
    when(() => api.downloadBytes('/member/fund-controls/audit-reports/2/file'))
        .thenAnswer((_) async => [1]);
    await pump(tester);
    final newer = tester.getTopLeft(find.text('অর্থবছর ২০২৫-২৬')).dy;
    final older = tester.getTopLeft(find.text('অর্থবছর ২০২৪-২৫')).dy;
    expect(newer, lessThan(older));
    expect(find.text('সব হিসাব মিলেছে'), findsOneWidget);
    expect(find.text('সারসংক্ষেপ লেখা হয়নি।'), findsOneWidget);
    expect(find.text('কোনো ফাইল সংযুক্ত নেই'), findsOneWidget);
    await tester.tap(find.text('ফাইল ডাউনলোড'));
    await tester.pumpAndSettle();
    expect(opened, ['audit-report-2025-26.pdf']);
  });

  testWidgets('a failing audit list does not hide the fund figures', (tester) async {
    when(() => api.getUri('/member/fund-controls/audit-reports')).thenThrow(_network);
    await pump(tester);
    expect(find.text('অডিট রিপোর্ট লোড করা যায়নি।'), findsOneWidget);
    expect(find.byType(TrendChart), findsOneWidget);
  });

  testWidgets('a failing summary keeps the period choice', (tester) async {
    when(() => api.getUri('/member/finance/summary', query: any(named: 'query'))).thenThrow(_network);
    await pump(tester);
    expect(find.text('তথ্য লোড করা যায়নি। আবার চেষ্টা করুন।'), findsOneWidget);
    expect(find.text('এই বছর'), findsOneWidget);
  });

  testWidgets('fits a narrow phone', (tester) async {
    await pump(tester, width: 320);
    await tester.tap(find.text('আরও ফিল্টার'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
