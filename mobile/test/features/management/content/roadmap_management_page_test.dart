import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/management/pages/roadmap_management_page.dart';
import 'package:kaundia_app/features/management/presentation/widgets/management_page_kit.dart';

import '../../../support/json_api.dart';

Map<String, dynamic> _item(int id, String text, String status) =>
    {'id': id, 'timeframe_id': 1, 'text': text, 'status': status, 'target_date': '2026-06-30', 'owner': 'সভাপতি', 'sort_order': id};
final _roadmap = {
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
      'items': [_item(1, 'রাস্তা মেরামত', 'planned'), _item(2, 'বাতি', 'done')],
    },
  ],
};

void main() {
  late JsonApi api;
  setUp(() => api = JsonApi({
        '/roadmap': _roadmap,
        '/admin/roadmap/archive': [
          {
            'archived_at': '2026-01-05T06:00:00Z',
            'total': 3,
            'done': 2,
            'items': [_item(9, 'পুরোনো কাজ', 'done')],
          },
        ],
      }, writeAnswers: {
        '/admin/roadmap/items': _roadmap,
        '/admin/roadmap/items/1': _roadmap,
        '/admin/roadmap/items/1/status': _roadmap,
        '/admin/roadmap/reorder': _roadmap,
        '/admin/roadmap/archive': const {'archived': 2},
      }));
  Future<void> open(WidgetTester tester) => pumpPage(tester, const RoadmapManagementPage(), api);

  testWidgets('counts and dates are in Bangla', (tester) async {
    await open(tester);
    expect(find.text(bnTexts.adminRoadmapOverall('২', '৮')), findsOneWidget);
    expect(find.text('২৫%'), findsOneWidget);
    expect(find.text('১/৪'), findsOneWidget);
    expect(find.text('৩০ জুন ২০২৬'), findsWidgets);
  });

  testWidgets('the members view is one tap away', (tester) async {
    await pumpRoutedPage(tester, const RoadmapManagementPage(), api);
    await tapOn(tester, find.text(bnTexts.adminRoadmapViewAsMember));
    expect(find.text('/roadmap'), findsOneWidget);
  });

  testWidgets('a new item needs a text and is then sent', (tester) async {
    await open(tester);
    await tapOn(tester, find.text(bnTexts.adminRoadmapAdd));
    await tapOn(tester, find.text(bnTexts.commonSave));
    expect(find.text(bnTexts.adminRoadmapErrorsTextRequired), findsOneWidget);
    expect(api.writes, isEmpty);
    await tester.enterText(find.widgetWithText(TextField, bnTexts.adminRoadmapFormText), 'ড্রেন');
    await tapOn(tester, find.text(bnTexts.commonSave));
    expect(api.writes.single.$2, '/admin/roadmap/items');
    expect(api.writes.single.$3, containsPair('text', 'ড্রেন'));
    expect(find.byType(FormSheet), findsNothing);
  });

  testWidgets('a failed save says so inside the open form', (tester) async {
    api.failWrites = true;
    await open(tester);
    await tapOn(tester, find.byIcon(Icons.edit_outlined).first);
    await tapOn(tester, find.text(bnTexts.commonSave));
    expect(find.byType(FormSheet), findsOneWidget);
    expect(find.descendant(of: find.byType(FormSheet), matching: find.text(bnTexts.adminRoadmapErrorsGeneric)),
        findsOneWidget);
  });

  testWidgets('status, order and delete reach the server', (tester) async {
    await open(tester);
    await tapOn(tester, find.widgetWithText(ChoiceChip, bnTexts.adminRoadmapStatusDone).first);
    await tapOn(tester, find.byTooltip(bnTexts.adminRoadmapMoveDown).first);
    await tapOn(tester, find.byIcon(Icons.delete_outline).first);
    expect(api.writes, hasLength(2), reason: 'delete asks first');
    await tapOn(tester, find.text(bnTexts.commonDelete).last);
    expect(api.writes.map((w) => '${w.$1} ${w.$2}'),
        ['POST /admin/roadmap/items/1/status', 'POST /admin/roadmap/reorder', 'DELETE /admin/roadmap/items/1']);
  });

  testWidgets('old cycles show a readable date and Bangla counts', (tester) async {
    await open(tester);
    await tapOn(tester, find.text(bnTexts.adminRoadmapArchiveHistory));
    expect(find.text('৫ জানুয়ারি ২০২৬'), findsOneWidget);
    expect(find.text(bnTexts.adminRoadmapArchiveCycleSummary('২', '৩')), findsOneWidget);
    expect(find.text('পুরোনো কাজ'), findsOneWidget);
  });

  testWidgets('archiving asks first', (tester) async {
    await open(tester);
    await tapOn(tester, find.text(bnTexts.adminRoadmapArchiveButton));
    expect(api.writes, isEmpty);
    await tapOn(tester, find.text(bnTexts.adminRoadmapArchiveConfirm));
    expect(api.writes.single.$2, '/admin/roadmap/archive');
  });

  testWidgets('a plan that cannot be read offers to try again', (tester) async {
    api.answers.remove('/roadmap');
    await open(tester);
    expect(find.text(bnTexts.adminRoadmapErrorsGeneric), findsOneWidget);
  });
}
