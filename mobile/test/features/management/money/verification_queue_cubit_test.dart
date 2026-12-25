import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/verifications_repository.dart';
import 'package:kaundia_app/features/management/domain/bulk_entities.dart';
import 'package:kaundia_app/features/management/domain/cost_share_verification_entities.dart';
import 'package:kaundia_app/features/management/domain/verification_row.dart';
import 'package:kaundia_app/features/management/presentation/bloc/verification_queue_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'verification_fixtures.dart';

class _MockRepo extends Mock implements VerificationsRepository {}

const _pending = SubmissionStatus.pending;
const _reviewed = ApiException(type: ApiExceptionType.server, statusCode: 409, errorCode: 'ALREADY_REVIEWED');
const _offline = ApiException(type: ApiExceptionType.network);

void main() {
  late _MockRepo repo;
  final a = installmentRow(1);
  final b = installmentRow(2, amount: '1000.10', method: 'nagad');
  final share = costShareRow(4);
  final fee = otherFeeRow(4, 'fee');
  final picnic = otherFeeRow(4, 'picnic');

  setUpAll(() {
    registerFallbackValue(VerificationKind.installment);
    registerFallbackValue(_pending);
    registerFallbackValue(a);
  });

  setUp(() {
    repo = _MockRepo();
    when(() => repo.list(VerificationKind.installment, any())).thenAnswer((_) async => [a, b]);
    when(() => repo.list(VerificationKind.costShare, any())).thenAnswer((_) async => [share]);
    when(() => repo.list(VerificationKind.otherFee, any())).thenAnswer((_) async => [fee, picnic]);
    when(repo.counts).thenAnswer((_) async => noCounts);
    when(() => repo.approve(any())).thenAnswer((_) async {});
    when(() => repo.reject(any(), any())).thenAnswer((_) async {});
  });

  Future<VerificationQueueCubit> started() async {
    final cubit = VerificationQueueCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.start();
    return cubit;
  }

  group('a list asked for before a decision', () {
    Future<void> decideMeanwhile(Future<void> Function(VerificationQueueCubit c) decide) async {
      final cubit = await started();
      final slow = Completer<List<VerificationRow>>();
      when(() => repo.list(any(), any())).thenAnswer((_) => slow.future);
      final loading = cubit.load();
      await decide(cubit);
      slow.complete([a, b]);
      await loading;
      expect(cubit.state.rows, [b]);
      expect(cubit.state.loading, isFalse);
    }

    test('does not bring an approved payment back', () => decideMeanwhile((c) => c.approve(a)));

    test('does not bring payments approved in bulk back', () {
      when(() => repo.bulkApprove(any())).thenAnswer((_) async => const BulkApproveResult(
          batchId: 'b',
          approvedCount: 1,
          approvedTotal: '500.00',
          approved: [BulkApprovedItem(kind: 'installment', id: 1)],
          failed: []));
      return decideMeanwhile((c) async {
        c.toggle(a);
        await c.bulkApprove();
      });
    });
  });

  group('loading', () {
    test('starts with pending installments and the counts', () async {
      when(repo.counts).thenAnswer(
          (_) async => const PendingVerificationCounts(installment: 2, costShare: 1, otherFee: 2, total: 5));
      final cubit = await started();
      expect(cubit.state.rows, [a, b]);
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.counts!.of(VerificationKind.otherFee), 2);
      verify(() => repo.list(VerificationKind.installment, _pending)).called(1);
    });

    test('missing counts are no error', () async {
      when(repo.counts).thenAnswer((_) async => throw _offline);
      final cubit = await started();
      expect(cubit.state.counts, isNull);
      expect(cubit.state.loadError, isNull);
    });

    test('a failed load is kept as an error; loading again recovers', () async {
      when(() => repo.list(any(), any())).thenAnswer((_) async => throw _offline);
      final cubit = await started();
      expect(cubit.state.loadError, _offline);
      expect(cubit.state.loading, isFalse);
      when(() => repo.list(any(), any())).thenAnswer((_) async => [a]);
      await cubit.load();
      expect(cubit.state.loadError, isNull);
      expect(cubit.state.rows, [a]);
    });

    test('another kind or status never shows the rows of the one before, nor "nothing to do"', () async {
      final cubit = await started();
      final seen = <(bool loading, int rows)>[];
      final sub = cubit.stream.listen((s) => seen.add((s.loading, s.rows.length)));
      await cubit.setKind(VerificationKind.costShare);
      await cubit.setStatus(SubmissionStatus.approved);
      await pumpEventQueue();
      await sub.cancel();
      expect(seen, [(true, 0), (false, 1), (true, 0), (false, 1)]);
      verify(() => repo.list(VerificationKind.costShare, SubmissionStatus.approved)).called(1);
    });

    test('a late answer for the queue that was left is ignored', () async {
      final slow = Completer<List<VerificationRow>>();
      when(() => repo.list(VerificationKind.installment, any())).thenAnswer((_) => slow.future);
      final cubit = VerificationQueueCubit(repository: repo);
      addTearDown(cubit.close);
      unawaited(cubit.start());
      await cubit.setKind(VerificationKind.costShare);
      slow.complete([a, b]);
      await pumpEventQueue();
      expect(cubit.state.rows, [share]);
      expect(cubit.state.loading, isFalse);
    });

    test('choosing the kind that is already open asks nothing', () async {
      final cubit = await started();
      await cubit.setKind(VerificationKind.installment);
      verify(() => repo.list(any(), any())).called(1);
    });
  });

  group('filters', () {
    test('search and method narrow the loaded rows; clearing brings them back', () async {
      final cubit = await started();
      cubit.setSearch('trx2');
      expect(cubit.state.visibleRows, [b]);
      cubit
        ..setSearch('')
        ..setMethod(VerificationMethod.bkash);
      expect(cubit.state.visibleRows, [a]);
      expect(cubit.state.hasFilters, isTrue);
      cubit.clearFilters();
      expect(cubit.state.visibleRows, [a, b]);
      expect(cubit.state.hasFilters, isFalse);
      verify(() => repo.list(any(), any())).called(1);
    });
  });

  group('one decision', () {
    test('approving drops the row and its tick, and reads the counts again', () async {
      final cubit = await started();
      cubit.toggle(a);
      expect(await cubit.approve(a), isNull);
      expect(cubit.state.rows, [b]);
      expect(cubit.state.selection, isEmpty);
      expect(cubit.state.busyKey, isNull);
      await pumpEventQueue();
      verify(repo.counts).called(2);
    });

    test('rejecting sends the reason', () async {
      final cubit = await started();
      expect(await cubit.reject(b, 'ভুল আইডি'), isNull);
      verify(() => repo.reject(b, 'ভুল আইডি')).called(1);
      expect(cubit.state.rows, [a]);
    });

    test('a failure is handed back, and list and counts are read again without a flash', () async {
      when(() => repo.approve(any())).thenAnswer((_) async => throw _reviewed);
      final cubit = await started();
      final flashes = <bool>[];
      final sub = cubit.stream.listen((s) => flashes.add(s.rows.isEmpty));
      when(() => repo.list(any(), any())).thenAnswer((_) async => [b]);
      expect(await cubit.approve(a), _reviewed);
      await pumpEventQueue();
      await sub.cancel();
      expect(cubit.state.busyKey, isNull);
      expect(cubit.state.rows, [b]);
      expect(flashes, everyElement(isFalse));
      verify(repo.counts).called(2);
    });

    test('while one decision runs no other is sent', () async {
      final running = Completer<void>();
      when(() => repo.approve(any())).thenAnswer((_) => running.future);
      final cubit = await started();
      final first = cubit.approve(a);
      expect(cubit.state.busyKey, a.key);
      expect(await cubit.approve(a), isNotNull, reason: 'the second tap did nothing');
      expect(await cubit.reject(b, 'ভুল আইডি'), isNotNull);
      running.complete();
      expect(await first, isNull);
      verify(() => repo.approve(a)).called(1);
      verifyNever(() => repo.reject(any(), any()));
    });

    test('leaving the page while a decision runs is safe', () async {
      final running = Completer<void>();
      when(() => repo.approve(any())).thenAnswer((_) => running.future);
      final cubit = await started();
      final first = cubit.approve(a);
      await cubit.close();
      running.complete();
      expect(await first, isNull);
    });
  });

  group('bulk approve', () {
    void answer({List<BulkApprovedItem> approved = const [], List<BulkFailedItem> failed = const []}) =>
        when(() => repo.bulkApprove(any())).thenAnswer((_) async => BulkApproveResult(
            batchId: 'b', approvedCount: approved.length, approvedTotal: '0.00', approved: approved, failed: failed));

    test('select all ticks what is visible; again unticks it', () async {
      final cubit = await started();
      cubit
        ..setMethod(VerificationMethod.nagad)
        ..toggleAll();
      expect(cubit.state.selection.keys, [b.key]);
      expect(cubit.state.allSelected, isTrue);
      cubit.clearFilters();
      expect(cubit.state.allSelected, isFalse);
      cubit.toggleAll();
      expect(cubit.state.selection.keys, [b.key, a.key]);
      cubit.toggleAll();
      expect(cubit.state.selection, isEmpty);
    });

    test('a selection survives switching the kind and is sent as one batch', () async {
      answer(
        approved: const [
          BulkApprovedItem(kind: 'installment', id: 1),
          BulkApprovedItem(kind: 'other_fee', id: 4, idRef: 'picnic:4'),
        ],
        failed: const [BulkFailedItem(kind: 'other_fee', id: 4, idRef: 'fee:4', code: 'NO_LONGER_DUE')],
      );
      final cubit = await started();
      cubit.toggle(a);
      await cubit.setKind(VerificationKind.otherFee);
      cubit
        ..toggle(fee)
        ..toggle(picnic);
      expect(cubit.state.selectedTotal, '700.20');

      await cubit.bulkApprove();
      expect(verify(() => repo.bulkApprove(captureAny())).captured.single, [a, fee, picnic]);
      expect(cubit.state.rows, [fee], reason: 'same id, other table');
      expect(cubit.state.selection.keys, [fee.key], reason: 'failed rows stay ticked');
      expect((cubit.state.bulkNotice! as BulkFinished).result.failed.single.code, 'NO_LONGER_DUE');
      await pumpEventQueue();
      verify(repo.counts).called(2);
    });

    test('any conflict means the list changed: ticks go, list and counts are read again', () async {
      for (final code in ['BULK_SELECTION_STALE', null]) {
        when(() => repo.bulkApprove(any())).thenAnswer((_) async =>
            throw ApiException(type: ApiExceptionType.server, statusCode: 409, errorCode: code));
        final cubit = await started();
        cubit.toggle(a);
        clearInteractions(repo);
        await cubit.bulkApprove();
        expect(cubit.state.bulkNotice, isA<BulkListChanged>());
        expect(cubit.state.selection, isEmpty);
        await pumpEventQueue();
        verify(() => repo.list(VerificationKind.installment, _pending)).called(1);
        verify(repo.counts).called(1);
      }
    });

    test('any other failure keeps the ticks', () async {
      when(() => repo.bulkApprove(any())).thenAnswer((_) async => throw _offline);
      final cubit = await started();
      cubit.toggle(a);
      await cubit.bulkApprove();
      expect(cubit.state.bulkNotice, const BulkFailed(_offline));
      expect(cubit.state.selection.keys, [a.key]);
      expect(cubit.state.bulkBusy, isFalse);
      cubit.toggle(b);
      expect(cubit.state.bulkNotice, isNull, reason: 'the next change clears the message');
    });

    test('nothing ticked or already running sends nothing', () async {
      final running = Completer<BulkApproveResult>();
      when(() => repo.bulkApprove(any())).thenAnswer((_) => running.future);
      final cubit = await started();
      await cubit.bulkApprove();
      verifyNever(() => repo.bulkApprove(any()));
      cubit.toggle(a);
      final first = cubit.bulkApprove();
      await cubit.bulkApprove();
      expect(await cubit.approve(b), isNotNull, reason: 'no single decision during a batch');
      running.complete(const BulkApproveResult(batchId: 'b', approvedCount: 0, approvedTotal: '0.00'));
      await first;
      verify(() => repo.bulkApprove(any())).called(1);
      verifyNever(() => repo.approve(any()));
    });

    test('reviewed rows cannot be ticked', () async {
      final cubit = await started();
      final done = VerificationRow.fromCostShare(
          AdminCostSharePayment.fromJson({...costShareJson(9), 'status': 'approved'}));
      cubit.toggle(done);
      expect(cubit.state.selection, isEmpty);
    });
  });
}
