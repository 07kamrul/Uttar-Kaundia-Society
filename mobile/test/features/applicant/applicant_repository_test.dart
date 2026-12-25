import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/applicant/data/applicant_repository.dart';
import 'package:kaundia_app/features/applicant/domain/applicant_application.dart';
import 'package:kaundia_app/features/applicant/domain/application_review.dart';
import 'package:kaundia_app/features/registration/domain/reg_flags.dart';
import 'package:kaundia_app/features/registration/domain/registration_form.dart';
import 'package:kaundia_app/features/registration/domain/submission_error_mapper.dart';
import 'package:mocktail/mocktail.dart';

import 'applicant_fixtures.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient api;
  late ApplicantRepository repo;

  setUpAll(() => registerFallbackValue(FormData()));
  setUp(() {
    api = _MockApiClient();
    repo = ApplicantRepository(apiClient: api, flagsProvider: () => const RegFlags(simplifiedUi: true, abroadAddress: true));
  });

  void stubGet(Map<String, dynamic> json) =>
      when(() => api.getUri('/applicant/application')).thenAnswer((_) async => json);

  group('getApplication', () {
    test('maps the status fields and drops unknown correction keys', () async {
      stubGet(applicantJson());
      final app = await repo.getApplication();
      expect(app.id, '41');
      expect(app.fullName, 'রহিম উদ্দিন');
      expect(app.status, SubmissionStatus.rejected);
      expect(app.canEdit, isTrue);
      expect(app.rejectionReason, 'দলিল অস্পষ্ট');
      expect(app.correctionFields, [CorrectionField.documents, CorrectionField.nominees]);
      expect(app.photoPath, 'uploads/photos/member_41/a.jpg');
      expect(app.submittedAt, DateTime(2026, 10, 1, 10));
      expect(app.resubmittedAt, isNull);
      expect(app.reviews.single.round, 1);
      expect(app.reviews.single.correctionFields, [CorrectionField.documents, CorrectionField.nominees]);
    });

    test('maps the stored application onto the wizard form', () async {
      stubGet(applicantJson());
      final f = (await repo.getApplication()).form;
      expect(f.fullName, 'রহিম উদ্দিন');
      expect(f.fatherOrHusband, 'করিম');
      expect(f.mother, 'আমেনা');
      expect(f.dob, '1980-02-03');
      expect(f.occupation, '');
      expect(f.nid, '1234567890');
      expect(f.mobile, '01712345678');
      expect(f.gender, Gender.male);
      expect(f.email, 'rahim@example.com');
      expect(f.hasWhatsapp, isTrue);
      expect(
          f.permanentAddress,
          const AddressDetail(
              house: '১', road: '২', postOffice: 'সাভার', upazila: 'সাভার', district: 'ঢাকা', division: 'ঢাকা'));
      expect(f.currentAddress, const AddressDetail());
      expect(f.currentAddressAbroad, isTrue);
      expect((f.currentCountry, f.currentCity, f.currentAddressText), ('AE', 'Dubai', 'Deira'));
      expect(f.urgentContactName, 'সালমা');
      expect(f.urgentContactRelation, 'স্ত্রী');
      expect(f.urgentContactMobile, '01812345678');
      expect(f.urgentContactAddress, 'সাভার');
      expect(f.receiptNo, 'R-1');
      expect(f.paymentMethod, PaymentMethod.bkash);
      expect(f.paymentAccountId, 7);
      expect(f.memberSignature, startsWith('data:image/png'));
      expect(f.submissionDate, '2026-10-01');
      expect(f.memberPhoto!.storedPath, 'uploads/photos/member_41/a.jpg');
      expect(f.receiptFile!.fileName, 'r.pdf');
      expect(f.declarationAccepted, isFalse, reason: 're-confirmed on every resubmission');
      expect(f.nominees, const [
        Nominee(name: 'সালমা', relation: 'স্ত্রী', mobile: '01812345678'),
      ]);

      expect(f.propertyCount, 1);
      final p = f.properties.single;
      expect(p.propertyType, ['জমি']);
      expect((p.khatianNo, p.dagNoCs, p.dagNoRs, p.holdingNumber), ('12', '101', '202', ''));
      expect((p.landQuantity, p.myShareQuantity), ('5', '2.5'));
      expect((p.ownership, p.jointOwnerCount), (OwnershipType.joint, 3));
      expect(p.applicableDocs.first.hasFile, isTrue);
      expect(p.applicableDocs.first.hasUpload, isFalse);
      expect(p.applicableDocs.first.fileName, 'khatian.pdf');
      expect(p.applicableDocs.last.hasFile, isFalse);
    });
  });

  group('submit', () {
    late FormData sent;
    late Directory dir;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('applicant');
      when(() => api.putMultipart('/applicant/application', any())).thenAnswer((i) async {
        sent = i.positionalArguments[1] as FormData;
        return applicantJson();
      });
      when(() => api.post('/applicant/application/resubmit', any()))
          .thenAnswer((_) async => {'status': 'pending', 'resubmission_count': 1});
      stubGet(applicantJson());
    });
    tearDown(() => dir.deleteSync(recursive: true));

    Map<String, dynamic> payload() =>
        jsonDecode(sent.fields.singleWhere((f) => f.key == 'payload').value) as Map<String, dynamic>;

    test('keeps stored files by path, uploads none of them, then resubmits', () async {
      final form = (await repo.getApplication()).form;
      await repo.submit(form, admissionFee: '500', subscription: '100');

      expect(sent.files, isEmpty);
      final docs = ((payload()['properties'] as List).single as Map)['applicable_docs'] as List;
      expect(docs, [
        {'doc_type': 'খতিয়ান/পর্চা', 'existing_file_path': 'uploads/docs/member_41/khatian.pdf'},
        {'doc_type': 'খাজনা/কর রশিদ'},
      ]);
      expect(payload()['payment_account_id'], 7);
      expect(payload()['payment_method'], 'bkash');
      verifyInOrder([
        () => api.putMultipart('/applicant/application', any()),
        () => api.post('/applicant/application/resubmit', any()),
      ]);
    });

    test('uploads only a replaced document', () async {
      final file = File('${dir.path}/new.pdf')..writeAsStringSync('%PDF');
      final form = (await repo.getApplication()).form;
      final p = form.properties.single;
      final replaced = form.copyWith(properties: [
        p.copyWith(applicableDocs: [
          p.applicableDocs.first.copyWith(fileName: 'new.pdf', path: file.path),
          p.applicableDocs.last,
        ]),
      ]);
      await repo.submit(replaced, admissionFee: '500', subscription: '100');

      expect(sent.files.map((f) => (f.key, f.value.filename)), [('doc_files', 'new.pdf')]);
      final docs = ((payload()['properties'] as List).single as Map)['applicable_docs'] as List;
      expect(docs.first, {'doc_type': 'খতিয়ান/পর্চা'});
    });

    Future<MappedSubmissionError> failWith(ApiException e) async {
      when(() => api.putMultipart(any(), any())).thenThrow(e);
      try {
        await repo.submit(const RegistrationForm(), admissionFee: '', subscription: '');
      } on ApiException catch (mapped) {
        return mapSubmissionError(mapped);
      }
      fail('expected an ApiException');
    }

    ApiException conflict(String code) =>
        ApiException(type: ApiExceptionType.server, statusCode: 409, errorCode: code);

    test('a locked application is reported as such', () async {
      final e = await failWith(conflict('APPLICATION_LOCKED'));
      expect(e.items.single.kind, SubmitErrorKind.applicationLocked);
      expect(e.step, isNull);
      verifyNever(() => api.post(any(), any()));
    });

    test('any other conflict is a duplicate identifier on step 1', () async {
      for (final code in ['DUPLICATE_IDENTIFIER', 'APPLICATION_PENDING', 'ALREADY_REGISTERED']) {
        final e = await failWith(conflict(code));
        expect(e.items.single.kind, SubmitErrorKind.duplicateIdentifier, reason: code);
        expect(e.step, 1);
      }
    });

    test('field errors keep pointing at the wizard step', () async {
      final e = await failWith(const ApiException(
        type: ApiExceptionType.validation,
        statusCode: 422,
        responseBody: {
          'detail': {
            'errors': [
              {'field': 'nominees.0.mobile', 'code': 'invalid'},
            ],
          },
        },
      ));
      expect(e.items.single.fieldRoot, 'nominees');
      expect(e.step, 3);
    });
  });

  group('correction steps', () {
    test('the wizard opens on the first flagged step', () {
      expect(firstStepToCorrect([CorrectionField.signature, CorrectionField.documents]), 2);
      expect(firstStepToCorrect(const []), isNull);
    });
  });

  group('history', () {
    Future<List<HistoryEntry>> history(Map<String, dynamic> json) async {
      stubGet(json);
      return reviewHistory(await repo.getApplication());
    }

    test('returned once: approval is still to come', () async {
      final h = await history(applicantJson());
      expect(h.map((e) => e.kind), [HistoryKind.submitted, HistoryKind.returned, HistoryKind.approved]);
      expect(h[1].reason, 'দলিল অস্পষ্ট');
      expect(h.last.isUpcoming, isTrue);
    });

    test('only a resubmission that happened is listed, with the latest date', () async {
      final h = await history(applicantJson(canEdit: false, status: 'pending', resubmissionCount: 1));
      expect(h.map((e) => e.kind),
          [HistoryKind.submitted, HistoryKind.returned, HistoryKind.resubmitted, HistoryKind.approved]);
      expect(h[2].date, DateTime(2026, 10, 5, 10));
    });

    test('view: needs correction, resubmitted, under review', () async {
      stubGet(applicantJson());
      expect(applicationView(await repo.getApplication()), ApplicationView.needsCorrection);
      stubGet(applicantJson(canEdit: false, status: 'pending', resubmissionCount: 1));
      expect(applicationView(await repo.getApplication()), ApplicationView.resubmitted);
      stubGet(applicantJson(canEdit: false, status: 'pending'));
      expect(applicationView(await repo.getApplication()), ApplicationView.underReview);
    });
  });
}
