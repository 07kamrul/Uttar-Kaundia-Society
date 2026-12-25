import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/member/data/resolution_book_repository.dart';
import 'package:kaundia_app/features/member/pages/resolution_book_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  late _MockApi api;
  late List<Map<String, dynamic>> queries;
  String? upcoming;

  setUp(() {
    api = _MockApi();
    queries = [];
    upcoming = '2026-04-02';
    when(() => api.getUri('/resolution-book/summary')).thenAnswer((_) async => {
          'total_meetings': 12,
          'meetings_this_year': 3,
          'average_attendance_percent': 71.5,
          'open_action_items': 4,
          'upcoming_meeting_date': upcoming,
          'recent_meetings': <dynamic>[],
        });
    when(() => api.getUri('/resolution-book/meetings', query: any(named: 'query'))).thenAnswer((i) async {
      queries.add(i.namedArguments[#query] as Map<String, dynamic>);
      return {
        'total': 1,
        'items': [
          {
            'id': 3,
            'meeting_no': 'M-2026-03',
            'date': '2026-03-05',
            'meeting_type': 'offline',
            'chairperson': 'রহিম',
            'status': 'completed',
            'resolution_count': 2,
            'attendance_present': 14,
            'attendance_total': 20,
            'attendance_percent': 70,
          },
        ],
      };
    });
  });

  Future<void> pump(WidgetTester tester) => pumpBn(
        tester,
        ResolutionBookPage(repository: ResolutionBookRepository(apiClient: api), canManage: false),
      );

  testWidgets('shows the next meeting and Bangla figures', (tester) async {
    await pump(tester);
    expect(find.text('পরবর্তী সভা'), findsOneWidget);
    expect(find.text('২ এপ্রিল ২০২৬'), findsOneWidget);
    expect(find.text('১২'), findsOneWidget);
    expect(find.text('৭১.৫%'), findsOneWidget);
    expect(find.text('৫ মার্চ ২০২৬'), findsOneWidget);
    expect(find.text('১৪/২০ উপস্থিত'), findsOneWidget);
    expect(find.text('২ টি সিদ্ধান্ত'), findsOneWidget);
  });

  testWidgets('no card without a next meeting', (tester) async {
    upcoming = null;
    await pump(tester);
    expect(find.text('পরবর্তী সভা'), findsNothing);
  });

  testWidgets('filters by date', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('rbDateFrom')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined).last); // type the date instead
    await tester.pumpAndSettle();
    await tester.tap(find.text('ঠিক আছে'));
    await tester.pumpAndSettle();
    expect(queries.last['date_from'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
  });
}
