import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/member/data/member_repository.dart';
import 'package:kaundia_app/features/member/domain/member_entities.dart';
import 'package:kaundia_app/features/member/pages/id_card_page.dart';
import 'package:kaundia_app/features/member/presentation/id_card_text.dart';
import 'package:kaundia_app/features/member/presentation/widgets/id_card_faces.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../support/pump_app.dart';

class _MockRepo extends Mock implements MemberRepository {}

MemberProfile _profile({String name = 'রহিম উদ্দিন', String status = 'approved', String? house = '১২'}) => MemberProfile(
      memberId: 'MBR-1',
      status: status,
      fullName: name,
      fatherOrHusband: 'করিম',
      mother: 'রহিমা',
      dob: '1990-01-05',
      nid: '1234567890',
      mobile: '+8801712345678',
      permanentUpazila: 'সাভার',
      permanentDistrict: 'ঢাকা',
      currentHouse: house,
      currentUpazila: house == null ? null : 'মিরপুর',
      urgentContactName: 'আমেনা',
      urgentContactMobile: '+8801812345678',
      receiptNo: 'R-77',
      submissionDate: '2026-02-03',
      memberPhotoUrl: '',
      receiptPhotoUrl: '',
      properties: const [],
      nominees: const [],
    );

void main() {
  final bn = AppLocalizationsBn();

  group('card text', () {
    test('the QR code carries the same content as the web card', () {
      expect(idCardQrData(_profile()), 'KAUNDIA|MBR-1|রহিম উদ্দিন');
    });

    test('dates print as day/month/year; a missing one is a dash', () {
      expect(idCardDate('1990-01-05'), '05/01/1990');
      expect(idCardDate(null), '—');
      expect(idCardDate('অজানা'), 'অজানা');
    });

    test('the current address wins over the permanent one', () {
      expect(idCardFullAddress(_profile()), '১২, মিরপুর');
      expect(idCardFullAddress(_profile(house: null)), 'সাভার, ঢাকা');
      expect(idCardShortAddress(_profile()), 'মিরপুর, ঢাকা');
    });
  });

  group('page', () {
    late _MockRepo repo;
    late List<(String, List<int>)> saved;

    setUp(() {
      repo = _MockRepo();
      saved = [];
      when(repo.getProfile).thenAnswer((_) async => _profile());
    });

    Future<void> open(WidgetTester tester, {CardCapture? capture}) => pumpBn(
          tester,
          IdCardPage(
            repository: repo,
            capture: capture ?? (_) async => [1, 2, 3],
            openFile: (bytes, name) async => saved.add((name, bytes)),
          ),
        );

    testWidgets('the front shows who the member is, with the QR code', (tester) async {
      await open(tester);
      expect(find.text('রহিম উদ্দিন'), findsOneWidget);
      expect(find.text('MBR-1'), findsOneWidget);
      expect(find.text(bn.idCardStatusApproved), findsOneWidget);
      expect(find.text('05/01/1990'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);
      expect(find.text(bn.idCardAuthority), findsNothing);
    });

    testWidgets('tapping the card turns it over, the buttons do the same', (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('idCardFace')));
      await tester.pumpAndSettle();
      expect(find.text(bn.idCardAuthority), findsOneWidget);
      expect(find.text('R-77'), findsOneWidget);
      expect(find.text('03/02/2026'), findsOneWidget);
      await tester.tap(find.text(bn.idCardFront));
      await tester.pumpAndSettle();
      expect(find.byType(QrImageView), findsOneWidget);
    });

    testWidgets('download stores the picture under the member id', (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('idCardDownload')));
      await tester.pumpAndSettle();
      expect(saved.single.$1, 'id-card-MBR-1.png');
      expect(saved.single.$2, [1, 2, 3]);
      expect(find.text(bn.idCardDownloadError), findsNothing);
    });

    testWidgets('a failed download says so and can be tried again', (tester) async {
      var attempts = 0;
      await open(tester, capture: (_) async => attempts++ == 0 ? throw StateError('no image') : [9]);
      await tester.tap(find.byKey(const Key('idCardDownload')));
      await tester.pumpAndSettle();
      expect(find.text(bn.idCardDownloadError), findsOneWidget);
      await tester.tap(find.byKey(const Key('idCardDownload')));
      await tester.pumpAndSettle();
      expect(find.text(bn.idCardDownloadError), findsNothing);
      expect(saved.single.$2, [9]);
    });

    testWidgets('a profile that cannot be loaded offers a retry', (tester) async {
      when(repo.getProfile).thenThrow(const ApiException(type: ApiExceptionType.server, statusCode: 500));
      await open(tester);
      expect(find.text(bn.idCardLoadError), findsOneWidget);
      when(repo.getProfile).thenAnswer((_) async => _profile());
      await tester.tap(find.text(bn.commonRetry));
      await tester.pumpAndSettle();
      expect(find.text('রহিম উদ্দিন'), findsOneWidget);
    });

    testWidgets('a very long name fits a narrow phone with large text', (tester) async {
      when(repo.getProfile).thenAnswer((_) async => _profile(name: 'মোহাম্মদ আব্দুর রহিম উদ্দিন চৌধুরী ' * 4));
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(appWith(IdCardPage(repository: repo)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('idCardFace')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('the picture holds both faces at print size', (tester) async {
    final boundary = GlobalKey();
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(appWith(Align(
      alignment: Alignment.topLeft,
      child: IdCardSheet(boundaryKey: boundary, profile: _profile()),
    )));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      List<int>? png;
      final capture = captureIdCard(boundary).then((bytes) => png = bytes);
      // Nothing draws frames in a test unless it is told to.
      for (var i = 0; i < 100 && png == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
      final codec = await ui.instantiateImageCodec(
        Uint8List.fromList(await capture.timeout(const Duration(seconds: 1))),
      );
      final image = (await codec.getNextFrame()).image;
      expect(image.width, 1010 * 2);
      expect(image.height, (640 * 2 + 32) * 2);
    });
  });
}
