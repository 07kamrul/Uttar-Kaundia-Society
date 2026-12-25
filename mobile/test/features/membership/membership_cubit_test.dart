import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/governance/data/membership_repository.dart';
import 'package:kaundia_app/features/governance/domain/membership_entities.dart';
import 'package:kaundia_app/features/governance/presentation/membership_cubit.dart';
import 'package:kaundia_app/shared/utils/file_utils.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements MembershipRepository {}

const _error = ApiException(type: ApiExceptionType.server, statusCode: 500);
const _input = MembershipApplicationInput(
  fullName: 'ক',
  fatherName: 'খ',
  motherName: 'গ',
  mobile: '+8801712345678',
  email: 'a@b.co',
  ownershipType: 'owner',
  addressHouse: '',
  consent: true,
);
final _docs = MembershipDocuments(
  nid: AttachedFile(path: '/x/nid.pdf', fileName: 'nid.pdf', mimeType: 'application/pdf'),
);

void main() {
  late _MockRepo repo;
  late MembershipCubit cubit;

  setUpAll(() {
    registerFallbackValue(_input);
    registerFallbackValue(const MembershipDocuments());
  });
  setUp(() {
    repo = _MockRepo();
    when(repo.applications).thenAnswer((_) async => const []);
    when(repo.appeals).thenAnswer((_) async => const []);
    when(repo.waivers).thenAnswer((_) async => const []);
    when(repo.actions).thenAnswer((_) async => const []);
    when(() => repo.submitApplication(any())).thenAnswer((_) async => 8);
    when(() => repo.uploadDocuments(any(), any())).thenAnswer((_) async {});
    cubit = MembershipCubit(repo);
  });
  tearDown(() => cubit.close());

  test('a list that failed is unknown, not empty: a notice must not be hidden', () async {
    when(repo.actions).thenThrow(_error);
    await cubit.load();
    expect(cubit.state.loadError, isNull);
    expect(cubit.state.data!.actions, isNull);
    expect(cubit.state.data!.waivers, isEmpty);
  });

  test('applications are required', () async {
    when(repo.applications).thenThrow(_error);
    await cubit.load();
    expect(cubit.state.loadError, _error);
  });

  test('an application with documents uploads them to the new record', () async {
    expect(await cubit.apply(_input, _docs), ApplyOutcome.sent);
    verify(() => repo.uploadDocuments(8, _docs)).called(1);
  });

  test('when only the upload fails the documents can be sent again without a second application', () async {
    when(() => repo.uploadDocuments(any(), any())).thenThrow(_error);
    expect(await cubit.apply(_input, _docs), ApplyOutcome.documentsNotSent);
    expect(cubit.hasUnsentDocuments, isTrue);

    when(() => repo.uploadDocuments(any(), any())).thenAnswer((_) async {});
    expect(await cubit.resendDocuments(), isTrue);
    expect(cubit.hasUnsentDocuments, isFalse);
    verify(() => repo.submitApplication(any())).called(1);
    verify(() => repo.uploadDocuments(8, _docs)).called(2);
  });

  test('a refused application reports failure and uploads nothing', () async {
    when(() => repo.submitApplication(any())).thenThrow(_error);
    expect(await cubit.apply(_input, _docs), ApplyOutcome.failed);
    expect(cubit.state.actionError, _error);
    verifyNever(() => repo.uploadDocuments(any(), any()));
  });

  test('a second tap while sending does nothing', () async {
    final first = cubit.apply(_input, const MembershipDocuments());
    expect(await cubit.apply(_input, const MembershipDocuments()), ApplyOutcome.failed);
    expect(await first, ApplyOutcome.sent);
    verify(() => repo.submitApplication(any())).called(1);
  });
}
