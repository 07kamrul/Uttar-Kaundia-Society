import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/member/data/roadmap_repository.dart';
import 'package:kaundia_app/features/member/pages/roadmap_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockApi extends Mock implements ApiClient {}

const _roadmap = {
  'last_updated': '2026-03-01T06:00:00Z',
  'totals': {'total': 8, 'done': 2, 'in_progress': 1, 'planned': 5, 'percent': 25},
  'timeframes': [
    {
      'id': 1,
      'key': 'short',
      'name_bn': 'স্বল্পমেয়াদি',
      'name_en': 'Short term',
      'target_window_bn': '২০২৬',
      'target_window_en': '2026',
      'sort_order': 1,
      'total': 4,
      'done': 1,
      'in_progress': 1,
      'planned': 2,
      'percent': 25,
      'items': [
        {'id': 1, 'timeframe_id': 1, 'text': 'রাস্তা মেরামত', 'status': 'planned', 'target_date': '2026-06-30'},
      ],
    },
  ],
};

const _activities = [
  {
    'id': 5,
    'activity_date': '2026-02-10',
    'title': 'কম্পিউটার প্রশিক্ষণ',
    'activity_type': 'training',
    'participants_count': 24,
  },
];

void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    when(() => api.getUri('/roadmap')).thenAnswer((_) async => _roadmap);
    when(() => api.getUri('/member/welfare-activities', query: {'limit': '20'}))
        .thenAnswer((_) async => _activities);
  });

  Future<void> pump(WidgetTester tester) =>
      pumpBn(tester, RoadmapPage(repository: RoadmapRepository(apiClient: api)));

  testWidgets('progress names done, total and percent in the right places', (tester) async {
    await pump(tester);
    expect(find.text('১/৪ সম্পন্ন — ২৫%'), findsOneWidget);
    expect(find.text('২৫%'), findsOneWidget);
  });

  testWidgets('the filter chips count in Bangla', (tester) async {
    await pump(tester);
    expect(find.descendant(of: find.byType(ChoiceChip), matching: find.textContaining(RegExp('[0-9]'))), findsNothing);
    expect(find.descendant(of: find.byType(ChoiceChip), matching: find.textContaining(RegExp('[০-৯]'))), findsWidgets);
  });

  testWidgets('the slides show the same progress', (tester) async {
    await pump(tester);
    await tester.tap(find.text('স্লাইড আকারে দেখুন'));
    await tester.pumpAndSettle();
    expect(find.text('২/৮ সম্পন্ন — ২৫%'), findsOneWidget);
  });

  testWidgets('a target date reads like every other date', (tester) async {
    await pump(tester);
    expect(find.text('লক্ষ্য: ৩০ জুন ২০২৬'), findsOneWidget);
  });

  testWidgets('lists recent welfare activities', (tester) async {
    await pump(tester);
    expect(find.text('সাম্প্রতিক কল্যাণমূলক কার্যক্রম'), findsOneWidget);
    expect(find.text('কম্পিউটার প্রশিক্ষণ'), findsOneWidget);
    expect(find.textContaining('১০ ফেব্রুয়ারি ২০২৬'), findsOneWidget);
    expect(find.textContaining('প্রশিক্ষণ'), findsWidgets);
    expect(find.textContaining('২৪ জন'), findsOneWidget);
  });

  testWidgets('hides the activities when they cannot be read', (tester) async {
    when(() => api.getUri('/member/welfare-activities', query: any(named: 'query')))
        .thenThrow(const ApiException(type: ApiExceptionType.network));
    await pump(tester);
    expect(find.text('সাম্প্রতিক কল্যাণমূলক কার্যক্রম'), findsNothing);
    expect(find.text('রাস্তা মেরামত'), findsOneWidget);
  });
}
