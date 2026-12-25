import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/format/bn_format.dart';
import 'package:kaundia_app/features/public_content/domain/content_search.dart';
import 'package:kaundia_app/features/public_content/event_detail_page.dart';
import 'package:kaundia_app/features/public_content/events_page.dart';
import 'package:kaundia_app/features/public_content/notice_detail_page.dart';
import 'package:kaundia_app/features/public_content/notices_page.dart';

import '../../support/json_api.dart';

Map<String, dynamic> notice(int id, {String? title, String body = 'বিবরণ', int? category}) => {
      'id': id,
      'title': title ?? 'নোটিশ-$id',
      'body': body,
      'category_id': category,
      'is_published': 1,
      'is_members_only': 0,
      'publish_at': '2026-03-05T10:00:00',
      'created_by': 1,
      'created_at': '2026-03-01T10:00:00',
      'updated_at': '2026-03-01T10:00:00',
    };

Map<String, dynamic> event(int id, String startAt, {int? category, String? location = 'মাঠ'}) => {
      'id': id,
      'title': 'অনুষ্ঠান-$id',
      'description': 'সবাই আসবেন',
      'location': location,
      'category_id': category,
      'start_at': startAt,
      'end_at': null,
      'is_published': 1,
      'is_members_only': 0,
      'created_by': 1,
      'created_at': '2026-03-01T10:00:00',
      'updated_at': '2026-03-01T10:00:00',
    };

const _future = '2099-04-06T18:30:00';
const _past = '2020-04-06T18:30:00';

Map<String, Object?> category(int id, String label) =>
    {'id': id, 'category': 'x', 'value': 'v', 'label': label, 'sort_order': 1, 'is_active': 1};

JsonApi feed({List<Object?>? notices, List<Object?>? events, bool categories = true}) => JsonApi({
      if (notices != null) '/public/notices': notices,
      if (events != null) '/public/events': events,
      if (categories) '/public/config-lists/notice_category': [category(4, 'সাধারণ সভা')],
      if (categories) '/public/config-lists/event_category': [category(7, 'ক্রীড়া')],
    });

void main() {
  final t = bnTexts;

  group('matchesQuery', () {
    test('finds every word in any field, whatever the case', () {
      expect(matchesQuery('water BILL', ['The Bill', 'about water']), isTrue);
      expect(matchesQuery('water gas', ['The Bill', 'about water']), isFalse);
    });
    test('an empty search finds everything', () => expect(matchesQuery('  ', [null]), isTrue));
  });

  test('bnTime shows only the time, in the digits of the language', () {
    final at = DateTime(2026, 4, 6, 8, 5);
    expect(bnTime(at), '০৮:০৫');
    expect(bnTime(at, locale: 'en'), '08:05');
  });

  group('notices list', () {
    testWidgets('shows date and category of a notice', (tester) async {
      await pumpRoutedPage(tester, const NoticesPage(), feed(notices: [notice(1, category: 4)], events: []));
      expect(find.text('নোটিশ-1'), findsOneWidget);
      expect(find.text('৫ মার্চ ২০২৬'), findsOneWidget);
      expect(find.text('সাধারণ সভা'), findsOneWidget);
    });

    testWidgets('still lists notices when categories and events cannot be read', (tester) async {
      await pumpRoutedPage(tester, const NoticesPage(), feed(notices: [notice(1, category: 4)], categories: false));
      expect(find.text('নোটিশ-1'), findsOneWidget);
      expect(find.text('সাধারণ সভা'), findsNothing);
    });

    testWidgets('searches in title and body and says when nothing matches', (tester) async {
      await pumpRoutedPage(
        tester,
        const NoticesPage(),
        feed(notices: [notice(1, body: 'পানির বিল'), notice(2, title: 'সভা')], events: []),
      );
      await tester.enterText(find.byType(TextField), 'পানির');
      await tester.pumpAndSettle();
      expect(find.text('নোটিশ-1'), findsOneWidget);
      expect(find.text('সভা'), findsNothing);

      await tester.enterText(find.byType(TextField), 'নেই এমন');
      await tester.pumpAndSettle();
      expect(find.text(t.noticesNoMatch), findsOneWidget);
    });

    testWidgets('shows ten at a time', (tester) async {
      await pumpRoutedPage(
        tester,
        const NoticesPage(),
        feed(notices: [for (var i = 1; i <= 12; i++) notice(i)], events: []),
      );
      expect(find.text('নোটিশ-10'), findsOneWidget);
      expect(find.text('নোটিশ-11'), findsNothing);
      await tapOn(tester, find.text(t.noticesLoadMore));
      expect(find.text('নোটিশ-12'), findsOneWidget);
      expect(find.text(t.noticesLoadMore), findsNothing);
    });

    testWidgets('lists the next three upcoming events, not past ones', (tester) async {
      await pumpRoutedPage(
        tester,
        const NoticesPage(),
        feed(notices: [notice(1)], events: [for (var i = 1; i <= 4; i++) event(i, _future), event(9, _past)]),
      );
      expect(find.text(t.homeLandingUpcomingEvents), findsOneWidget);
      expect(find.text('অনুষ্ঠান-3'), findsOneWidget);
      expect(find.text('অনুষ্ঠান-4'), findsNothing);
      expect(find.text('অনুষ্ঠান-9'), findsNothing);
      expect(find.text('১৮:৩০ · মাঠ'), findsNWidgets(3));
    });

    testWidgets('does not claim there are no events when they could not be read', (tester) async {
      await pumpRoutedPage(tester, const NoticesPage(), feed(notices: [notice(1)]));
      expect(find.text(t.eventsNoUpcoming), findsNothing);
    });

    testWidgets('has the tabs notices and events', (tester) async {
      await pumpRoutedPage(tester, const NoticesPage(), feed(notices: [], events: []));
      expect(find.byKey(const Key('contentTab_notices')), findsOneWidget);
      expect(find.byKey(const Key('contentTab_events')), findsOneWidget);
      expect(find.text(t.noticesEmpty), findsOneWidget);
    });

    testWidgets('a tap opens the notice, the tab opens the events', (tester) async {
      await pumpRoutedPage(tester, const NoticesPage(), feed(notices: [notice(1)], events: []));
      await tapOn(tester, find.text('নোটিশ-1'));
      expect(find.text('/notices/1'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await pumpRoutedPage(tester, const NoticesPage(), feed(notices: [notice(1)], events: []));
      await tapOn(tester, find.byKey(const Key('contentTab_events')));
      expect(find.text('/events'), findsOneWidget);
    });

    testWidgets('a failed read can be repeated', (tester) async {
      final api = JsonApi({});
      await pumpRoutedPage(tester, const NoticesPage(), api);
      expect(find.text(t.noticesErrorsLoadFailed), findsOneWidget);
      api.answers['/public/notices'] = [notice(1)];
      await tapOn(tester, find.text(t.commonRetry));
      expect(find.text('নোটিশ-1'), findsOneWidget);
    });
  });

  group('notice details', () {
    Future<void> open(WidgetTester tester, {String web = 'https://example.org'}) => pumpRoutedPage(
          tester,
          NoticeDetailPage(id: '1', webBaseUrl: web),
          feed(notices: [for (var i = 1; i <= 5; i++) notice(i, category: i == 1 ? 4 : null)]),
        );

    testWidgets('shows the category and three other notices', (tester) async {
      await open(tester);
      expect(find.text('সাধারণ সভা'), findsOneWidget);
      expect(find.text(t.noticesMoreNotices), findsOneWidget);
      expect(find.text('নোটিশ-4'), findsOneWidget);
      expect(find.text('নোটিশ-5'), findsNothing);
    });

    testWidgets('copies the web address of the notice', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));
      await open(tester);
      await tester.tap(find.text(t.noticesCopyLink));
      await tester.pump();
      await tester.pump();
      expect(copied, 'https://example.org/notices/1');
      expect(find.text(t.noticesLinkCopied), findsOneWidget);
    });

    testWidgets('says when copying failed', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') throw PlatformException(code: 'no');
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));
      await open(tester);
      await tester.tap(find.text(t.noticesCopyLink));
      await tester.pump();
      await tester.pump();
      expect(find.text(t.noticesCopyFailed), findsOneWidget);
    });

    testWidgets('offers no link when the web address is not configured', (tester) async {
      await open(tester, web: '');
      expect(find.text('নোটিশ-1'), findsOneWidget);
      expect(find.text(t.noticesCopyLink), findsNothing);
    });

    testWidgets('a removed notice says so and still shows others', (tester) async {
      await pumpRoutedPage(tester, const NoticeDetailPage(id: '99'), feed(notices: [notice(1)]));
      expect(find.text(t.noticesNotFound), findsOneWidget);
      expect(find.text('নোটিশ-1'), findsOneWidget);
    });
  });

  group('events', () {
    testWidgets('upcoming shows category, time and place; past shows done and date', (tester) async {
      await pumpRoutedPage(
        tester,
        const EventsPage(),
        feed(events: [event(1, _future, category: 7), event(2, _past)]),
      );
      expect(find.text('ক্রীড়া'), findsOneWidget);
      expect(find.text('১৮:৩০ · মাঠ'), findsOneWidget);
      expect(find.text(t.eventsDone), findsOneWidget);
      expect(find.text('৬ এপ্রিল ২০২০'), findsOneWidget);
      expect(find.byKey(const Key('contentTab_events')), findsOneWidget);
    });

    testWidgets('empty sections say so', (tester) async {
      await pumpRoutedPage(tester, const EventsPage(), feed(events: []));
      expect(find.text(t.eventsNoUpcoming), findsOneWidget);
      expect(find.text(t.eventsNoPast), findsOneWidget);
    });

    testWidgets('details show state, category, start and place', (tester) async {
      await pumpRoutedPage(tester, const EventDetailPage(id: '1'), feed(events: [event(1, _future, category: 7)]));
      expect(find.text(t.eventsUpcoming), findsOneWidget);
      expect(find.text('ক্রীড়া'), findsOneWidget);
      expect(find.text('৬ এপ্রিল ২০৯৯, ১৮:৩০'), findsOneWidget);
      expect(find.text('সবাই আসবেন'), findsOneWidget);
    });

    testWidgets('a past event is marked done', (tester) async {
      await pumpRoutedPage(tester, const EventDetailPage(id: '2'), feed(events: [event(2, _past)]));
      expect(find.text(t.eventsDone), findsOneWidget);
    });

    testWidgets('an unknown event and a failed read are explained', (tester) async {
      await pumpRoutedPage(tester, const EventDetailPage(id: '5'), feed(events: []));
      expect(find.text(t.eventsNotFound), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await pumpRoutedPage(tester, const EventsPage(), JsonApi({}));
      expect(find.text(t.eventsErrorsLoadFailed), findsOneWidget);
    });
  });
}
