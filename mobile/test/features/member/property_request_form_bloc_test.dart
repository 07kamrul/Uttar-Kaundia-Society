import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/member/data/member_repository.dart';
import 'package:kaundia_app/features/member/domain/member_entities.dart';
import 'package:kaundia_app/features/member/presentation/bloc/property_request_form_bloc.dart';
import 'package:kaundia_app/features/registration/data/config_list_repository.dart';
import 'package:kaundia_app/shared/utils/file_utils.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements MemberRepository {}

class _MockLists extends Mock implements ConfigListRepository {}

class _FakeInput extends Fake implements PropertyRequestInput {}

class _FakeRequest extends Fake implements MemberPropertyRequest {}

MemberProfile _profile(List<MemberProperty> properties) => MemberProfile(
      memberId: 'MBR-1',
      status: 'approved',
      fullName: 'রহিম',
      fatherOrHusband: 'করিম',
      mother: 'রহিমা',
      dob: '1990-01-01',
      mobile: '+8801712345678',
      memberPhotoUrl: '',
      receiptPhotoUrl: '',
      properties: properties,
      nominees: const [],
    );

const _property = MemberProperty(
  id: 'p1',
  propertyType: ['land'],
  propertyTypeOther: 'other',
  khatianNo: 'K1',
  dagNoCs: 'C1',
  dagNoRs: 'R1',
  holdingNumber: 'H1',
  landQuantity: '5',
  myShareQuantity: '2.5',
  ownership: 'যৌথ',
  jointOwnerCount: 3,
  coOwners: [
    MemberCoOwner(id: 'c1', ownerName: 'Karim', ownerPhone: '+8801712345678'),
  ],
  applicableDocs: [
    MemberPropertyDoc(id: 'd1', docType: 'deed', filePath: 'uploads/d1.pdf'),
  ],
);

const _validForm = PropertyRequestFormState(
  status: PropertyRequestFormStatus.ready,
  propertyType: ['land'],
  propertyTypeOther: '  ',
  khatianNo: ' K1 ',
  dagNoCs: 'C1',
  dagNoRs: 'R1',
  holdingNumber: ' H ',
  landQuantity: '5',
  myShareQuantity: '2.5',
  ownership: 'একক',
);

void main() {
  late _MockRepo repo;
  late Directory tmp;

  setUpAll(() {
    registerFallbackValue(_FakeInput());
    tmp = Directory.systemTemp.createTempSync('property_form_bloc_test');
  });

  tearDownAll(() => tmp.deleteSync(recursive: true));

  setUp(() {
    repo = _MockRepo();
  });

  PropertyRequestFormBloc build() => PropertyRequestFormBloc(repository: repo);

  PropertyRequestInput captured() =>
      verify(() => repo.createPropertyRequest(captureAny())).captured.single
          as PropertyRequestInput;

  void stubCreate() => when(() => repo.createPropertyRequest(any()))
      .thenAnswer((_) async => _FakeRequest());

  test('initial state', () {
    final bloc = build();
    expect(bloc.state.status, PropertyRequestFormStatus.loading);
    expect(bloc.state.formValid, isFalse);
    bloc.close();
  });

  group('initialize', () {
    for (final id in [null, '']) {
      blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
        'add mode (propertyId=${id ?? 'null'}) is ready without a fetch',
        build: build,
        act: (b) => b.add(PropertyRequestFormInitialized(propertyId: id)),
        expect: () => [
          predicate<PropertyRequestFormState>(
              (s) => s.status == PropertyRequestFormStatus.ready && !s.isEdit),
        ],
        verify: (_) => verifyNever(() => repo.getProfile()),
      );
    }

    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'edit mode prefills from the matching profile property',
      build: () {
        when(() => repo.getProfile())
            .thenAnswer((_) async => _profile(const [_property]));
        return build();
      },
      act: (b) => b.add(const PropertyRequestFormInitialized(propertyId: 'p1')),
      expect: () => [
        predicate<PropertyRequestFormState>((s) =>
            s.status == PropertyRequestFormStatus.loading &&
            s.isEdit &&
            s.propertyId == 'p1'),
        predicate<PropertyRequestFormState>((s) =>
            s.status == PropertyRequestFormStatus.ready &&
            s.propertyType.single == 'land' &&
            s.propertyTypeOther == 'other' &&
            s.khatianNo == 'K1' &&
            s.dagNoCs == 'C1' &&
            s.dagNoRs == 'R1' &&
            s.holdingNumber == 'H1' &&
            s.landQuantity == '5' &&
            s.myShareQuantity == '2.5' &&
            s.ownership == 'যৌথ' &&
            s.jointOwnerCount == 3 &&
            s.coOwners.single.ownerName == 'Karim' &&
            s.existingDocs.single.filePath == 'uploads/d1.pdf' &&
            s.existingDocs.single.keep),
      ],
    );

    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'edit mode maps null optionals to empty strings',
      build: () {
        when(() => repo.getProfile()).thenAnswer((_) async => _profile(const [
              MemberProperty(
                  id: 'p2',
                  propertyType: ['flat'],
                  coOwners: [],
                  applicableDocs: []),
            ]));
        return build();
      },
      act: (b) => b.add(const PropertyRequestFormInitialized(propertyId: 'p2')),
      verify: (b) {
        expect(b.state.status, PropertyRequestFormStatus.ready);
        expect(b.state.khatianNo, '');
        expect(b.state.ownership, '');
        expect(b.state.propertyTypeOther, '');
      },
    );

    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'fails when the property is not in the profile',
      build: () {
        when(() => repo.getProfile())
            .thenAnswer((_) async => _profile(const [_property]));
        return build();
      },
      act: (b) =>
          b.add(const PropertyRequestFormInitialized(propertyId: 'missing')),
      verify: (b) {
        expect(b.state.status, PropertyRequestFormStatus.failure);
        expect(b.state.error, isTrue);
      },
    );

    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'fails when the profile request fails',
      build: () {
        when(() => repo.getProfile())
            .thenThrow(const ApiException(type: ApiExceptionType.network));
        return build();
      },
      act: (b) => b.add(const PropertyRequestFormInitialized(propertyId: 'p1')),
      verify: (b) {
        expect(b.state.status, PropertyRequestFormStatus.failure);
        expect(b.state.error, isTrue);
      },
    );
  });

  blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
    'offers the property types configured by the committee',
    build: () {
      final lists = _MockLists();
      when(() => lists.getValues('property_type', any()))
          .thenAnswer((_) async => ['জমি', 'দোকান']);
      return PropertyRequestFormBloc(repository: repo, configLists: lists);
    },
    act: (b) => b.add(const PropertyRequestFormInitialized()),
    verify: (b) {
      expect(b.state.status, PropertyRequestFormStatus.ready);
      expect(b.state.propertyTypes, ['জমি', 'দোকান']);
    },
  );

  group('field and row edits', () {
    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'field change updates every provided field and clears submitError',
      build: build,
      seed: () => const PropertyRequestFormState(submitError: 'x'),
      act: (b) => b.add(const PropertyRequestFormFieldChanged(
        propertyType: ['flat'],
        propertyTypeOther: 'o',
        khatianNo: 'k',
        dagNoCs: 'c',
        dagNoRs: 'r',
        holdingNumber: 'h',
        landQuantity: '1',
        myShareQuantity: '2',
        ownership: 'w',
      )),
      expect: () => [
        predicate<PropertyRequestFormState>((s) =>
            s.propertyType.single == 'flat' &&
            s.propertyTypeOther == 'o' &&
            s.khatianNo == 'k' &&
            s.dagNoCs == 'c' &&
            s.dagNoRs == 'r' &&
            s.holdingNumber == 'h' &&
            s.landQuantity == '1' &&
            s.myShareQuantity == '2' &&
            s.ownership == 'w' &&
            s.submitError == null),
      ],
    );

    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'adds, edits and removes new docs (out-of-range edit ignored)',
      build: build,
      act: (b) {
        b.add(const PropertyRequestFormDocAdded());
        b.add(const PropertyRequestFormDocAdded());
        b.add(const PropertyRequestFormDocChanged(
            0, FormDocRow(docType: 'deed', localPath: '/x.pdf')));
        b.add(const PropertyRequestFormDocChanged(
            -1, FormDocRow(docType: 'bad')));
        b.add(const PropertyRequestFormDocRemoved(1));
      },
      expect: () => [
        predicate<PropertyRequestFormState>((s) => s.newDocs.length == 1),
        predicate<PropertyRequestFormState>((s) => s.newDocs.length == 2),
        predicate<PropertyRequestFormState>((s) =>
            s.newDocs[0].docType == 'deed' && !s.newDocs[0].isIncomplete),
        predicate<PropertyRequestFormState>(
            (s) => s.newDocs.length == 1 && s.newDocs.single.docType == 'deed'),
      ],
    );

    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'toggles an existing doc keep flag (out-of-range ignored)',
      build: build,
      seed: () => const PropertyRequestFormState(existingDocs: [
        FormDocRow(docType: 'deed', filePath: 'a.pdf'),
      ]),
      act: (b) {
        b.add(const PropertyRequestFormExistingDocKeepChanged(0, keep: false));
        b.add(const PropertyRequestFormExistingDocKeepChanged(3, keep: false));
      },
      expect: () => [
        predicate<PropertyRequestFormState>((s) => !s.existingDocs[0].keep),
      ],
    );
  });

  group('submit', () {
    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'invalid form only marks submitAttempted',
      build: build,
      act: (b) => b.add(const PropertyRequestFormSubmitted()),
      expect: () => [
        predicate<PropertyRequestFormState>((s) =>
            s.submitAttempted && s.propertyTypeMissing && s.khatianNoMissing),
      ],
      verify: (_) => verifyNever(() => repo.createPropertyRequest(any())),
    );

    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'add: sends trimmed payload with action=add and no property id',
      build: () {
        stubCreate();
        return build();
      },
      seed: () => _validForm.copyWith(
        propertyId: 'ignored',
        jointOwnerCount: () => 4,
        landQuantity: '৫.৫',
      ),
      act: (b) => b.add(const PropertyRequestFormSubmitted()),
      expect: () => [
        predicate<PropertyRequestFormState>((s) => s.submitAttempted),
        predicate<PropertyRequestFormState>(
            (s) => s.status == PropertyRequestFormStatus.submitting),
        predicate<PropertyRequestFormState>(
            (s) => s.status == PropertyRequestFormStatus.submitted),
      ],
      verify: (_) {
        final i = captured();
        expect(i.action, PropertyRequestAction.add);
        expect(i.propertyId, isNull);
        expect(i.payload.khatianNo, 'K1');
        expect(i.payload.holdingNumber, 'H');
        expect(i.payload.propertyTypeOther, isNull);
        expect(i.payload.landQuantity, '5.5');
        expect(i.payload.jointOwnerCount, isNull,
            reason: 'single ownership has no joint owners');
        expect(i.payload.toApiJson()['joint_owner_count'], isNull);
        expect(i.newDocFiles, isEmpty);
      },
    );

    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'edit: keeps ticked existing docs, drops unticked, uploads new files',
      build: () {
        stubCreate();
        return build();
      },
      seed: () {
        final f = File('${tmp.path}${Platform.pathSeparator}new.pdf')
          ..writeAsBytesSync([7, 8]);
        return _validForm.copyWith(
          isEdit: true,
          propertyId: 'p1',
          propertyTypeOther: ' other ',
          existingDocs: const [
            FormDocRow(docType: 'deed', filePath: 'keep.pdf'),
            FormDocRow(docType: 'tax', filePath: 'drop.pdf', keep: false),
            FormDocRow(docType: 'nopath'),
          ],
          newDocs: [FormDocRow(docType: 'map', localPath: f.path)],
        );
      },
      act: (b) async {
        b.add(const PropertyRequestFormSubmitted());
        await b.stream.firstWhere((s) => s.status == PropertyRequestFormStatus.submitted);
      },
      verify: (b) {
        expect(b.state.status, PropertyRequestFormStatus.submitted);
        final i = captured();
        expect(i.action, PropertyRequestAction.edit);
        expect(i.propertyId, 'p1');
        expect(i.payload.propertyTypeOther, 'other');
        expect(i.payload.docs.map((d) => '${d.docType}:${d.keepPath}'),
            ['deed:keep.pdf', 'map:null']);
        expect(i.newDocFiles.single.bytes, [7, 8]);
        expect(i.newDocFiles.single.fileName, 'new.pdf');
      },
    );

    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'edit of a joint property keeps its owner count and named co-owners',
      build: () {
        stubCreate();
        when(() => repo.getProfile())
            .thenAnswer((_) async => _profile(const [_property]));
        return build();
      },
      act: (b) async {
        b.add(const PropertyRequestFormInitialized(propertyId: 'p1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        b.add(const PropertyRequestFormSubmitted());
      },
      wait: const Duration(milliseconds: 100),
      verify: (_) {
        // Approving an edit overwrites both on the server.
        final json = captured().payload.toApiJson();
        expect(json['joint_owner_count'], 3);
        expect(json['co_owners'], [
          {'owner_name': 'Karim', 'owner_phone': '+8801712345678'},
        ]);
      },
    );

    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'oversized document stops the submit with docFileSizeError',
      build: build,
      seed: () {
        final f = File('${tmp.path}${Platform.pathSeparator}big.pdf')
          ..writeAsBytesSync(List.filled(maxUploadBytes + 1, 0));
        return _validForm.copyWith(
            newDocs: [FormDocRow(docType: 'deed', localPath: f.path)]);
      },
      act: (b) async {
        b.add(const PropertyRequestFormSubmitted());
        await b.stream.firstWhere((s) => s.submitError != null);
      },
      verify: (b) {
        expect(b.state.status, PropertyRequestFormStatus.ready);
        expect(b.state.submitError, 'docFileSizeError');
        verifyNever(() => repo.createPropertyRequest(any()));
      },
    );

    blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
      'business error surfaces its message',
      build: () {
        when(() => repo.createPropertyRequest(any())).thenThrow(
            const ApiException(
                type: ApiExceptionType.business,
                businessMessage: 'pending request exists'));
        return build();
      },
      seed: () => _validForm,
      act: (b) => b.add(const PropertyRequestFormSubmitted()),
      verify: (b) {
        expect(b.state.status, PropertyRequestFormStatus.ready);
        expect(b.state.submitError, 'pending request exists');
      },
    );

    for (final type in [
      ApiExceptionType.network,
      ApiExceptionType.server,
      ApiExceptionType.validation,
    ]) {
      blocTest<PropertyRequestFormBloc, PropertyRequestFormState>(
        'non-business $type falls back to submitFailed',
        build: () {
          when(() => repo.createPropertyRequest(any())).thenThrow(
              ApiException(type: type, fieldErrors: const {'a': 'b'}));
          return build();
        },
        seed: () => _validForm,
        act: (b) => b.add(const PropertyRequestFormSubmitted()),
        verify: (b) {
          expect(b.state.status, PropertyRequestFormStatus.ready);
          expect(b.state.submitError, 'submitFailed');
        },
      );
    }
  });
}
