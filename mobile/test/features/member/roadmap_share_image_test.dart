import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/member/data/roadmap_repository.dart';
import 'package:kaundia_app/features/member/domain/roadmap_entities.dart';
import 'package:kaundia_app/features/member/pages/roadmap_page.dart';
import 'package:kaundia_app/features/member/presentation/widgets/roadmap_share_image.dart';
import 'package:kaundia_app/shared/utils/capture_image.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/json_api.dart';
import '../../support/pump_app.dart';

class _MockRepo extends Mock implements RoadmapRepository {}

Roadmap _roadmap({int items = 2}) => Roadmap(
      lastUpdated: '2026-03-01T06:00:00Z',
      totals: const RoadmapProgress(total: 8, done: 2, inProgress: 1, planned: 5, percent: 25),
      timeframes: [
        RoadmapTimeframe(
          id: '1',
          key: 'short',
          nameBn: 'স্বল্পমেয়াদি',
          nameEn: 'Short term',
          windowBn: '২০২৬',
          windowEn: '2026',
          sortOrder: 1,
          progress: const RoadmapProgress(total: 4, done: 1, inProgress: 1, planned: 2, percent: 25),
          items: [
            for (var i = 0; i < items; i++)
              RoadmapItem(
                id: '$i',
                timeframeId: '1',
                text: 'কাজ নম্বর $i ${'দীর্ঘ বিবরণ ' * 40}',
                status: RoadmapStatus.values[i % 3],
                targetDate: null,
                owner: null,
                note: null,
                sortOrder: i,
                completedAt: null,
                updatedAt: null,
              ),
          ],
        ),
      ],
    );

void main() {
  Future<void> pumpImage(WidgetTester tester, GlobalKey key, Roadmap roadmap) async {
    tester.view.physicalSize = roadmapImageSize;
    tester.view.devicePixelRatio = 1;
    // The phone's text size must not change the picture.
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(appWith(RoadmapShareImage(boundaryKey: key, roadmap: roadmap)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('the picture shows the title, the date and each column\'s progress', (tester) async {
    await pumpImage(tester, GlobalKey(), _roadmap());
    expect(find.text(bnTexts.memberRoadmapTitle), findsOneWidget);
    expect(find.textContaining('১ মার্চ ২০২৬'), findsOneWidget);
    expect(find.text('২৫%'), findsOneWidget);
    expect(find.text('স্বল্পমেয়াদি'), findsOneWidget);
    expect(find.text(bnTexts.memberRoadmapProgressShort('১', '৪', '২৫')), findsOneWidget);
    expect(find.textContaining('কাজ নম্বর'), findsNWidgets(2));
    expect(find.textContaining('আরও'), findsNothing);
  });

  testWidgets('plans that do not fit are counted instead of cut off', (tester) async {
    await pumpImage(tester, GlobalKey(), _roadmap(items: 30));
    final shown = find.textContaining('কাজ নম্বর').evaluate().length;
    expect(shown, inInclusiveRange(3, 12));
    final digits = String.fromCharCodes('${30 - shown}'.codeUnits.map((c) => c - 0x30 + 0x09E6));
    expect(find.text(bnTexts.memberRoadmapImageMore(digits)), findsOneWidget);
  });

  testWidgets('it is saved at 1600 × 1000', (tester) async {
    final key = GlobalKey();
    await pumpImage(tester, key, _roadmap());
    await tester.runAsync(() async {
      List<int>? png;
      final capture = captureBoundary(key).then((bytes) => png = bytes);
      for (var i = 0; i < 100 && png == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
      final codec = await ui.instantiateImageCodec(Uint8List.fromList(await capture.timeout(const Duration(seconds: 1))));
      final image = (await codec.getNextFrame()).image;
      expect((image.width, image.height), (1600, 1000));
    });
  });

  group('the button on the page', () {
    late _MockRepo repo;
    setUp(() {
      repo = _MockRepo();
      when(() => repo.getRoadmap()).thenAnswer((_) async => _roadmap());
      when(() => repo.memberActivities(limit: any(named: 'limit'))).thenAnswer((_) async => const []);
    });

    testWidgets('draws the picture and opens the file', (tester) async {
      String? name;
      var wasDrawn = false;
      await pumpBn(
          tester,
          RoadmapPage(
            repository: repo,
            capture: (key) async {
              wasDrawn = key.currentContext != null;
              return [1];
            },
            openFile: (_, fileName) async => name = fileName,
          ));
      await tapOn(tester, find.text(bnTexts.memberRoadmapActionsImage));
      expect(wasDrawn, isTrue);
      expect(name, matches(r'^roadmap-\d{4}-\d{2}-\d{2}\.png$'));
      expect(find.byType(RoadmapShareImage), findsNothing);
    });

    testWidgets('says so when the picture cannot be made', (tester) async {
      await pumpBn(tester, RoadmapPage(repository: repo, capture: (_) async => throw StateError('no')));
      await tapOn(tester, find.text(bnTexts.memberRoadmapActionsImage));
      expect(find.text(bnTexts.memberRoadmapExportError), findsOneWidget);
    });
  });
}
