import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/picnic_payments_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements AdminRepository {}

const _payment = AdminPicnicPayment(
  id: 1,
  memberId: 5,
  headPrice: 100,
  additionalPrice: 50,
  additionalCount: 1,
  total: 150,
  paymentDate: '2026-02-01',
);

const _page =
    PicnicPaymentsPage(items: [_payment], totalCollected: 150, count: 1);

const _failures = <String, ApiException>{
  'network': ApiException(type: ApiExceptionType.network),
  'validation': ApiException(
      type: ApiExceptionType.validation, fieldErrors: {'member_id': 'bad'}),
  'business':
      ApiException(type: ApiExceptionType.business, businessMessage: 'x'),
  'server': ApiException(type: ApiExceptionType.server, statusCode: 500),
};

void main() {
  late _MockRepo repo;

  setUp(() {
    repo = _MockRepo();
    when(() => repo.getPicnicPayments(
          memberId: any(named: 'memberId'),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
        )).thenAnswer((_) async => _page);
  });

  PicnicPaymentsBloc build() => PicnicPaymentsBloc(repository: repo);

  test('initial state is loading with empty filters', () {
    final bloc = build();
    expect(bloc.state.loading, isTrue);
    expect(bloc.state.memberFilter, isNull);
    expect(bloc.state.dateFrom, '');
    expect(bloc.state.items, isEmpty);
    bloc.close();
  });

  blocTest<PicnicPaymentsBloc, PicnicPaymentsState>(
    'load success populates items, total and count',
    build: build,
    act: (b) => b.add(const PicnicPaymentsLoadRequested()),
    verify: (b) {
      expect(b.state.items, [_payment]);
      expect(b.state.totalCollected, 150);
      expect(b.state.count, 1);
      expect(b.state.loading, isFalse);
      expect(b.state.error, isNull);
    },
  );

  for (final entry in _failures.entries) {
    blocTest<PicnicPaymentsBloc, PicnicPaymentsState>(
      'load failure (${entry.key}) exposes error',
      build: () {
        when(() => repo.getPicnicPayments(
              memberId: any(named: 'memberId'),
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
            )).thenThrow(entry.value);
        return build();
      },
      act: (b) => b.add(const PicnicPaymentsLoadRequested()),
      verify: (b) {
        expect(b.state.loading, isFalse);
        expect(b.state.error, same(entry.value));
      },
    );
  }

  group('member filter', () {
    blocTest<PicnicPaymentsBloc, PicnicPaymentsState>(
      'parses a numeric id and reloads with it',
      build: build,
      act: (b) => b.add(const PicnicPaymentsMemberFilterChanged(raw: '42')),
      verify: (b) {
        expect(b.state.memberFilter, 42);
        verify(() => repo.getPicnicPayments(
            memberId: 42,
            dateFrom: any(named: 'dateFrom'),
            dateTo: any(named: 'dateTo'))).called(1);
      },
    );

    for (final raw in <String?>[null, '', 'abc']) {
      blocTest<PicnicPaymentsBloc, PicnicPaymentsState>(
        'raw "$raw" clears the filter',
        build: build,
        act: (b) => b.add(PicnicPaymentsMemberFilterChanged(raw: raw)),
        verify: (b) => expect(b.state.memberFilter, isNull),
      );
    }
  });

  group('date range', () {
    blocTest<PicnicPaymentsBloc, PicnicPaymentsState>(
      'updates from/to without loading, keeping unset side',
      build: build,
      act: (b) {
        b.add(const PicnicPaymentsDateRangeChanged(from: '2026-01-01'));
        b.add(const PicnicPaymentsDateRangeChanged(to: '2026-02-01'));
      },
      verify: (b) {
        expect(b.state.dateFrom, '2026-01-01');
        expect(b.state.dateTo, '2026-02-01');
        verifyNever(() => repo.getPicnicPayments(
              memberId: any(named: 'memberId'),
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
            ));
      },
    );

    test('load sends the dates as filters', () async {
      final bloc = build()
        ..add(const PicnicPaymentsDateRangeChanged(
            from: '2026-01-01', to: '2026-02-01'))
        ..add(const PicnicPaymentsLoadRequested());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      verify(() => repo.getPicnicPayments(
          memberId: null,
          dateFrom: '2026-01-01',
          dateTo: '2026-02-01')).called(1);
      await bloc.close();
    });
  });

  blocTest<PicnicPaymentsBloc, PicnicPaymentsState>(
    'reset clears all filters and reloads',
    build: build,
    act: (b) async {
      b.add(const PicnicPaymentsMemberFilterChanged(raw: '7'));
      b.add(const PicnicPaymentsDateRangeChanged(from: '2026-01-01'));
      await Future<void>.delayed(Duration.zero);
      b.add(const PicnicPaymentsFiltersReset());
    },
    verify: (b) {
      expect(b.state.memberFilter, isNull);
      expect(b.state.dateFrom, '');
      expect(b.state.items, [_payment]);
    },
  );
}
