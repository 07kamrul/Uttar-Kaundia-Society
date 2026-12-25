import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/navigation/nav_items.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/core/router/guards.dart';
import 'package:kaundia_app/features/plot_boundary/data/boundary_review_repository.dart';
import 'package:kaundia_app/features/plot_boundary/presentation/pages/boundary_review_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:kaundia_app/shared/widgets/widgets.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/blank_tile_provider.dart';
import '../../support/pump_app.dart';

class _MockApi extends Mock implements ApiClient {}

const _list = '/admin/plot-boundaries';
const _disputes = '/admin/boundary-disputes';

Map<String, dynamic> _geometry([double shift = 0]) => {
      'type': 'Polygon',
      'coordinates': [
        [
          [90.3230 + shift, 23.8090],
          [90.3230 + shift, 23.8095],
          [90.3236 + shift, 23.8090],
          [90.3230 + shift, 23.8090],
        ]
      ],
    };

Map<String, dynamic> _row(int id, {String status = 'pending', String? rs = '120', Object? geometry = true}) => {
      'id': id,
      'property_id': 70 + id,
      'member_id': 5,
      'member_name': 'রহিম উদ্দিন',
      'member_mobile': '01712345678',
      'rs_dag': rs,
      'cs_dag': '55',
      'khatian_no': '9',
      'land_quantity': '5',
      'status': status,
      'live_version_id': status == 'approved' ? 30 : null,
      'pending_version_id': status == 'pending' ? 31 : null,
      'live_review_status': null,
      'pending_review_status': status == 'pending' ? 'pending' : null,
      'is_disputed': false,
      'current_version': 2,
      'geometry': geometry == true ? _geometry() : geometry,
      'computed_area_sqm': 1700.5,
      'computed_area_shotangsho': 42.02,
      'rs_plot_no': '120',
      'rs_match_pct': 87.5,
      'review_note': status == 'rejected' ? 'দাগ মিলছে না' : null,
      'is_deleted': status == 'deleted',
      'deleted_reason': status == 'deleted' ? 'ভুল প্লট' : null,
      'deleted_at': null,
    };

ApiException _error(int code, {String? errorCode, Object? body}) => ApiException(
      type: code == 422 ? ApiExceptionType.validation : ApiExceptionType.server,
      statusCode: code,
      message: 'raw server text',
      errorCode: errorCode,
      responseBody: body,
    );

void main() {
  final bn = AppLocalizationsBn();
  late _MockApi api;
  late List<(List<int>, String)> opened;

  setUp(() {
    api = _MockApi();
    opened = [];
    when(() => api.getUri('$_list/pending/count')).thenAnswer((_) async => {'count': 3});
    when(() => api.getUri('/admin/rs-dag-layer', query: any(named: 'query')))
        .thenAnswer((_) async => {'type': 'FeatureCollection', 'features': <Object>[]});
    when(() => api.getUri(_list, query: any(named: 'query')))
        .thenAnswer((_) async => [_row(1), _row(2, rs: '345')]);
  });

  Future<void> open(WidgetTester tester, {bool canManage = true}) => pumpBn(
        tester,
        BoundaryReviewPage(
          repository: BoundaryReviewRepository(apiClient: api),
          canManage: canManage,
          tileProvider: BlankTileProvider(),
          reasonSuggestions: () async => ['অন্য সীমানার উপর পড়েছে'],
          openFile: (bytes, name) async => opened.add((bytes, name)),
        ),
      );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openFirst(WidgetTester tester) => tap(tester, find.byKey(const Key('boundaryRow1')));

  Map<String, dynamic> lastQuery() =>
      verify(() => api.getUri(_list, query: captureAny(named: 'query'))).captured.last as Map<String, dynamic>;

  group('queue', () {
    testWidgets('starts with what is waiting and shows how many', (tester) async {
      await open(tester);
      expect(lastQuery(), {'status': 'pending'});
      expect(find.textContaining('RS ১২০'), findsOneWidget);
      expect(find.textContaining('RS ৩৪৫'), findsOneWidget);
      expect(find.text(bn.plotBoundariesCount('২')), findsOneWidget);
      expect(find.text('৩'), findsOneWidget);
    });

    testWidgets('the search narrows by dag, member or Bangla digits', (tester) async {
      await open(tester);
      await tester.enterText(find.byKey(const Key('boundarySearch')), '৩৪৫');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('boundaryRow1')), findsNothing);
      expect(find.byKey(const Key('boundaryRow2')), findsOneWidget);
    });

    testWidgets('deleted boundaries are asked for explicitly', (tester) async {
      await open(tester);
      await tap(tester, find.widgetWithText(ChoiceChip, bn.plotMapStatusDeleted));
      expect(lastQuery(), {'status': 'deleted', 'include_deleted': 'true'});
    });

    testWidgets('a failed load can be retried', (tester) async {
      when(() => api.getUri(_list, query: any(named: 'query'))).thenThrow(_error(500));
      await open(tester);
      expect(find.text(bn.plotBoundariesLoadFailed), findsOneWidget);
      expect(find.textContaining('raw'), findsNothing);
      when(() => api.getUri(_list, query: any(named: 'query'))).thenAnswer((_) async => <Object>[]);
      await tap(tester, find.text(bn.commonRetry));
      expect(find.text(bn.plotBoundariesEmpty), findsOneWidget);
    });
  });

  group('review', () {
    testWidgets('shows the declared facts beside the shape', (tester) async {
      await open(tester);
      await openFirst(tester);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text(bn.plotBoundariesPendingNotice), findsOneWidget);
      expect(find.text(bn.plotBoundariesRsMatchValue('১২০', '৮৭.৫')), findsOneWidget);
      expect(find.text('#৭১'), findsOneWidget);
      await tap(tester, find.text(bn.plotBoundariesBackToList));
      expect(find.byKey(const Key('boundaryRow2')), findsOneWidget);
    });

    testWidgets('a boundary without a shape says so', (tester) async {
      when(() => api.getUri(_list, query: any(named: 'query'))).thenAnswer((_) async => [_row(1, geometry: null)]);
      await open(tester);
      await openFirst(tester);
      expect(find.byType(FlutterMap), findsNothing);
      expect(find.text(bn.plotBoundariesNoGeometry), findsOneWidget);
    });

    testWidgets('approves the waiting version with an optional note', (tester) async {
      when(() => api.post('/admin/plot-boundary-versions/31/approve', any()))
          .thenAnswer((_) async => _row(1, status: 'approved'));
      await open(tester);
      await openFirst(tester);
      await tap(tester, find.byKey(const Key('boundaryApprove')));
      await tap(tester, find.widgetWithText(FilledButton, bn.plotBoundariesApprove).last);
      verify(() => api.post('/admin/plot-boundary-versions/31/approve', {'note': null})).called(1);
      expect(find.text(bn.plotBoundariesApproved), findsOneWidget);
    });

    testWidgets('rejecting needs a reason, which can be picked', (tester) async {
      when(() => api.post('/admin/plot-boundary-versions/31/reject', any()))
          .thenAnswer((_) async => _row(1, status: 'rejected'));
      await open(tester);
      await openFirst(tester);
      await tap(tester, find.byKey(const Key('boundaryReject')));
      final confirm = find.widgetWithText(FilledButton, bn.plotBoundariesReject).last;
      await tap(tester, confirm);
      expect(find.text(bn.plotBoundariesNoteNeeded), findsOneWidget);
      verifyNever(() => api.post(any(), any()));
      await tap(tester, find.widgetWithText(ActionChip, 'অন্য সীমানার উপর পড়েছে'));
      await tap(tester, confirm);
      verify(() => api.post('/admin/plot-boundary-versions/31/reject', {'note': 'অন্য সীমানার উপর পড়েছে'})).called(1);
      expect(find.text(bn.plotBoundariesRejected), findsOneWidget);
    });

    testWidgets('a decision made by someone else is explained', (tester) async {
      when(() => api.post(any(), any())).thenThrow(_error(409, errorCode: 'NOT_PENDING'));
      await open(tester);
      await openFirst(tester);
      await tap(tester, find.byKey(const Key('boundaryApprove')));
      await tap(tester, find.widgetWithText(FilledButton, bn.plotBoundariesApprove).last);
      expect(find.text(bn.plotBoundariesAlreadyDecided), findsOneWidget);
      expect(find.textContaining('raw'), findsNothing);
    });

    testWidgets('deleting needs a reason of three letters', (tester) async {
      when(() => api.delete('$_list/1', any())).thenAnswer((_) async => _row(1, status: 'deleted'));
      await open(tester);
      await openFirst(tester);
      await tap(tester, find.byKey(const Key('boundaryDelete')));
      final confirm = find.widgetWithText(FilledButton, bn.commonDelete).last;
      await tester.enterText(find.byType(TextField).last, 'না');
      await tap(tester, confirm);
      expect(find.text(bn.plotBoundariesReasonShort), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'ভুল প্লট');
      await tap(tester, confirm);
      verify(() => api.delete('$_list/1', {'reason': 'ভুল প্লট'})).called(1);
      expect(find.text(bn.plotBoundariesDeleted), findsOneWidget);
    });

    testWidgets('shows the version history', (tester) async {
      when(() => api.getUri('$_list/1/versions')).thenAnswer((_) async => [
            {
              'id': 31,
              'version': 2,
              'geometry': _geometry(),
              'computed_area_sqm': 1700.5,
              'review_status': 'superseded',
              'change_type': 'edit',
              'submitted_by_role': 'admin',
              'changed_by_member_id': null,
              'changed_by_admin_id': 4,
              'review_note': 'ঠিক আছে',
              'note': null,
              'created_at': '2026-12-01T10:00:00Z',
            }
          ]);
      await open(tester);
      await openFirst(tester);
      await tap(tester, find.byKey(const Key('boundaryVersions')));
      expect(find.textContaining(bn.plotMapStatusSuperseded), findsOneWidget);
      expect(find.textContaining('ঠিক আছে'), findsOneWidget);
      expect(find.textContaining(bn.plotBoundariesByAdmin('৪')), findsOneWidget);
    });

    testWidgets('saves the evidence as a file', (tester) async {
      when(() => api.getUri('$_list/1/evidence')).thenAnswer((_) async => {'type': 'FeatureCollection'});
      await open(tester);
      await openFirst(tester);
      await tap(tester, find.byKey(const Key('boundaryEvidence')));
      expect(opened.single.$2, 'boundary-1-evidence.geojson');
      expect(jsonDecode(utf8.decode(opened.single.$1)), {'type': 'FeatureCollection'});
    });

    testWidgets('a reviewer without manage rights only decides', (tester) async {
      await open(tester, canManage: false);
      expect(find.text(bn.plotBoundariesTabDisputes), findsNothing);
      expect(find.byKey(const Key('boundaryAdd')), findsNothing);
      await openFirst(tester);
      expect(find.byKey(const Key('boundaryApprove')), findsOneWidget);
      expect(find.byKey(const Key('boundaryVersions')), findsOneWidget);
      for (final key in ['boundaryEdit', 'boundaryDelete', 'boundaryEvidence']) {
        expect(find.byKey(Key(key)), findsNothing);
      }
    });
  });

  group('drawing', () {
    Future<void> tapMap(WidgetTester tester, Offset offset) async {
      await tester.tapAt(tester.getCenter(find.byType(FlutterMap)) + offset);
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('an edit sends the property and asks before overlapping', (tester) async {
      when(() => api.put('$_list/1', any())).thenThrow(_error(409, errorCode: 'OVERLAP_CONFIRMATION_REQUIRED', body: {
        'detail': {
          'code': 'OVERLAP_CONFIRMATION_REQUIRED',
          'overlaps': [
            {'boundary_id': 8, 'overlap_area_sqm': 12.5}
          ],
        }
      }));
      await open(tester);
      await openFirst(tester);
      await tap(tester, find.byKey(const Key('boundaryEdit')));
      final save = find.byKey(const Key('shapeSave'));
      await tap(tester, save);
      expect(find.text(bn.plotBoundariesOverlapConfirm), findsOneWidget);
      expect(find.textContaining('#৮'), findsOneWidget);
      when(() => api.put('$_list/1', any())).thenAnswer((_) async => _row(1, status: 'approved'));
      await tap(tester, find.byKey(const Key('shapeAcceptOverlap')));
      await tap(tester, save);
      final bodies = verify(() => api.put('$_list/1', captureAny())).captured.cast<Map<String, dynamic>>();
      expect(bodies.first['property_id'], 71);
      expect(bodies.first['confirm_overlap'], isFalse);
      expect(bodies.last['confirm_overlap'], isTrue);
      expect(bodies.last['geometry'], _geometry());
      expect(find.text(bn.plotBoundariesSaved), findsOneWidget);
    });

    Future<void> openNew(WidgetTester tester) async {
      await open(tester);
      await tap(tester, find.byKey(const Key('boundaryAdd')));
      for (final at in const [Offset(-80, -80), Offset(80, -80), Offset(0, 80)]) {
        await tapMap(tester, at);
      }
      await tester.pumpAndSettle();
    }

    final corner = find.byIcon(Icons.location_on);

    testWidgets('a long press removes one corner; corners are easy to hit', (tester) async {
      await openNew(tester);
      expect(corner, findsNWidgets(3));
      expect(tester.getSize(find.ancestor(of: corner.first, matching: find.byType(GestureDetector)).first),
          const Size(48, 48));
      await tester.longPress(corner.first);
      await tester.pumpAndSettle();
      expect(corner, findsNWidgets(2));
    });

    testWidgets('going back asks before the drawing is thrown away', (tester) async {
      await openNew(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(bn.plotBoundariesDiscardTitle), findsOneWidget);
      await tap(tester, find.text(bn.commonCancel));
      expect(corner, findsNWidgets(3));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, find.text(bn.plotBoundariesDiscardConfirm));
      expect(find.byKey(const Key('shapeSave')), findsNothing);
    });

    testWidgets('nothing drawn: back leaves at once', (tester) async {
      await open(tester);
      await tap(tester, find.byKey(const Key('boundaryAdd')));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shapeSave')), findsNothing);
    });

    testWidgets('back waits while a shape is being saved', (tester) async {
      final answer = Completer<Object>();
      when(() => api.post(_list, any())).thenAnswer((_) => answer.future);
      await openNew(tester);
      await tester.enterText(find.byKey(const Key('shapeMemberId')), '5');
      await tester.enterText(find.byKey(const Key('shapePropertyId')), '79');
      await tester.pump();
      await tester.tap(find.byKey(const Key('shapeSave')));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('shapeSave')), findsOneWidget);
      expect(find.text(bn.plotBoundariesDiscardTitle), findsNothing);
      answer.complete(_row(9, status: 'approved'));
      await tester.pumpAndSettle();
      expect(find.text(bn.plotBoundariesSaved), findsOneWidget);
    });

    testWidgets('a new boundary needs both numbers and a closed shape', (tester) async {
      when(() => api.post(_list, any())).thenAnswer((_) async => _row(9, status: 'approved'));
      await open(tester);
      await tap(tester, find.byKey(const Key('boundaryAdd')));
      final save = find.byKey(const Key('shapeSave'));
      expect(tester.widget<AppButton>(save).onPressed, isNull);
      await tester.enterText(find.byKey(const Key('shapeMemberId')), '৫');
      await tester.enterText(find.byKey(const Key('shapePropertyId')), '৭৯');
      await tapMap(tester, const Offset(-80, -80));
      await tapMap(tester, const Offset(80, -80));
      await tapMap(tester, const Offset(0, 80));
      await tester.pumpAndSettle();
      await tap(tester, save);
      final body = verify(() => api.post(_list, captureAny())).captured.single as Map<String, dynamic>;
      expect(body['member_id'], 5);
      expect(body['property_id'], 79);
      expect(((body['geometry'] as Map)['coordinates'] as List).first, hasLength(4));
    });
  });

  group('disputes', () {
    Map<String, dynamic> dispute(String status) => {
          'id': 4,
          'boundary_id': 1,
          'other_boundary_id': 8,
          'overlap_area_sqm': 12.5,
          'note': 'সীমানা মিলছে না',
          'status': status,
          'resolution_note': status == 'open' ? null : 'মাপা হয়েছে',
        };

    testWidgets('an open dispute is settled with a note of five letters', (tester) async {
      when(() => api.getUri(_disputes, query: any(named: 'query'))).thenAnswer((_) async => [dispute('open')]);
      when(() => api.post('$_disputes/4/resolve', any())).thenAnswer((_) async => dispute('resolved'));
      await open(tester);
      await tap(tester, find.text(bn.plotBoundariesTabDisputes));
      verify(() => api.getUri(_disputes, query: {'status': 'open'})).called(1);
      expect(find.textContaining('১২.৫'), findsOneWidget);
      await tap(tester, find.text(bn.plotBoundariesResolve));
      final confirm = find.widgetWithText(FilledButton, bn.commonConfirmModalConfirmButton);
      await tester.enterText(find.byType(TextField).last, 'ok');
      await tap(tester, confirm);
      expect(find.text(bn.plotBoundariesNoteShort), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'মাপা হয়েছে');
      await tap(tester, confirm);
      verify(() => api.post('$_disputes/4/resolve', {'resolution_note': 'মাপা হয়েছে', 'dismiss': false})).called(1);
    });

    testWidgets('a closed dispute shows how it ended', (tester) async {
      when(() => api.getUri(_disputes, query: any(named: 'query'))).thenAnswer((_) async => [dispute('dismissed')]);
      await open(tester);
      await tap(tester, find.text(bn.plotBoundariesTabDisputes));
      expect(find.textContaining('মাপা হয়েছে'), findsOneWidget);
      expect(find.text(bn.plotBoundariesResolve), findsNothing);
    });
  });

  testWidgets('fits a small phone, and back returns to the list', (tester) async {
    await open(tester);
    useTallViewport(tester, width: 340, height: 700);
    await tester.pumpAndSettle();
    await openFirst(tester);
    await tap(tester, find.byKey(const Key('boundaryEdit')));
    expect(find.byKey(const Key('shapeSave')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(bn.plotBoundariesPendingNotice), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('boundarySearch')), findsOneWidget);
  });

  testWidgets('a slow answer never replaces a newer list', (tester) async {
    await open(tester);
    final slow = Completer<List<Object>>();
    when(() => api.getUri(_list, query: {'status': 'approved'})).thenAnswer((_) => slow.future);
    when(() => api.getUri(_list, query: {'status': 'rejected'}))
        .thenAnswer((_) async => [_row(6, status: 'rejected')]);
    await tester.tap(find.widgetWithText(ChoiceChip, bn.plotMapStatusApproved));
    await tester.pump();
    await tester.tap(find.widgetWithText(ChoiceChip, bn.plotMapStatusRejected));
    await tester.pumpAndSettle();
    slow.complete([_row(5, status: 'approved')]);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('boundaryRow6')), findsOneWidget);
    expect(find.byKey(const Key('boundaryRow5')), findsNothing);
  });

  test('the page is in the organisation menu for reviewers only', () {
    List<String> routes(bool Function(String) can) => [
          for (final g in AppNav.adminGroups(landingTier: LandingTier.management, can: can, adminConsole: true))
            for (final i in g.items) i.route,
        ];
    expect(routes((p) => p == 'boundary.review'), contains('/plot-boundaries'));
    expect(routes((p) => p == 'manage_finance'), isNot(contains('/plot-boundaries')));
    expect(requiredPermissionFor('/plot-boundaries'), ['boundary.review']);
  });
}
