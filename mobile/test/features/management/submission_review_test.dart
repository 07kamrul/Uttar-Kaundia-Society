import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/applicant/domain/application_review.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/domain/admin_mappers.dart';
import 'package:kaundia_app/features/management/pages/submission_detail_page.dart';
import 'package:kaundia_app/features/management/presentation/bloc/submission_detail_bloc.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockApi extends Mock implements ApiClient {}

class _MockRepo extends Mock implements AdminRepository {}

const _server = ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'Traceback secret');

/// A 1x1 PNG, the way the registration form stores a drawn signature.
const _signature = 'data:image/png;base64,'
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

SubmissionDetail _detail({
  String status = 'pending',
  String? memberCode,
  String? notification,
  String? reason,
  int resubmissions = 0,
  String admissionFee = '1000',
  String? account,
  String? signature,
}) =>
    <String, dynamic>{
      'id': 9,
      'status': status,
      'full_name': 'রহিম উদ্দিন',
      'mobile': '01712345678',
      'created_at': '2026-01-05T00:00:00Z',
      'admission_fee': admissionFee,
      'subscription': '500',
      'receipt_no': 'TX9',
      'payment_method': 'বিকাশ',
      'payment_account_snapshot': account,
      'member_id': memberCode,
      'member_signature': signature,
      'rejection_reason': reason,
      'notification_status': notification,
      'resubmission_count': resubmissions,
      'properties': [
        {'id': 33, 'property_type': ['জমি'], 'applicable_docs': <dynamic>[]},
      ],
      'nominees': <dynamic>[],
    }.toDetailEntity();

ApplicationReview _review() => ApplicationReview(
      id: '1',
      round: 1,
      decision: ReviewDecision.rejected,
      reason: 'ছবি স্পষ্ট নয়',
      correctionFields: const [CorrectionField.photo],
      createdAt: DateTime(2026, 1, 7),
    );

void main() {
  final bn = AppLocalizationsBn();
  setUpAll(() => registerFallbackValue(<CorrectionField>[]));

  group('AdminRepository', () {
    late _MockApi api;
    late AdminRepository repo;
    setUp(() {
      api = _MockApi();
      repo = AdminRepository(apiClient: api);
      when(() => api.post(any(), any())).thenAnswer((_) async => {'status': 'rejected', 'email_sent': true});
    });

    test('a rejection names the sections to correct', () async {
      final sent = await repo.rejectSubmission('9', 'কারণ', const [CorrectionField.photo, CorrectionField.urgentContact]);

      expect(sent, isTrue);
      verify(() => api.post('/admin/submissions/9/reject', {
            'reason': 'কারণ',
            'correction_fields': ['photo', 'urgent_contact'],
          })).called(1);
    });

    test('reads the review rounds', () async {
      when(() => api.getUri('/admin/submissions/9/reviews')).thenAnswer((_) async => {
            'reviews': [
              {
                'id': 1,
                'round': 1,
                'decision': 'rejected',
                'reason': 'ছবি স্পষ্ট নয়',
                'correction_fields': ['photo', 'something_new'],
                'created_at': '2026-01-07T00:00:00',
              }
            ],
          });

      expect(await repo.reviewHistory('9'), [_review()]);
    });

    test('sends the applicant login again', () async {
      expect(await repo.resendApplicantLogin('9'), isTrue);
      verify(() => api.post('/admin/submissions/9/resend-credentials', {})).called(1);
    });
  });

  test('the detail carries resubmissions and the account paid into', () {
    final d = _detail(resubmissions: 2, account: 'bKash 017');

    expect(d.resubmissionCount, 2);
    expect(d.paymentAccountSnapshot, 'bKash 017');
  });

  group('SubmissionDetailBloc', () {
    blocTest<SubmissionDetailBloc, SubmissionDetailState>(
      'keeps "not notified" when the rejection e-mail failed',
      build: () {
        final repo = _MockRepo();
        when(() => repo.rejectSubmission(any(), any(), any())).thenAnswer((_) async => false);
        return SubmissionDetailBloc(repository: repo, id: '9');
      },
      seed: () => SubmissionDetailData(loading: false, submission: _detail(account: 'bKash 017')),
      act: (b) => b.add(const SubmissionDetailRejectRequested('কারণ')),
      verify: (b) {
        final s = b.state.submission!;
        expect(s.status, SubmissionStatus.rejected);
        expect(s.rejectionReason, 'কারণ');
        expect(s.notificationStatus, 'failed');
        expect(s.paymentAccountSnapshot, 'bKash 017');
      },
    );

    blocTest<SubmissionDetailBloc, SubmissionDetailState>(
      'marks the applicant as notified after a successful resend',
      build: () {
        final repo = _MockRepo();
        when(() => repo.resendRejectionNotification(any())).thenAnswer((_) async => true);
        return SubmissionDetailBloc(repository: repo, id: '9');
      },
      seed: () => SubmissionDetailData(
        loading: false,
        submission: _detail(status: 'rejected', notification: 'failed', reason: 'কারণ'),
      ),
      act: (b) => b.add(const SubmissionDetailResendNotificationRequested()),
      verify: (b) => expect(b.state.submission!.notificationStatus, 'sent'),
    );
  });

  group('page', () {
    late _MockRepo repo;

    setUp(() {
      repo = _MockRepo();
      when(() => repo.reviewHistory(any())).thenAnswer((_) async => [_review()]);
    });

    Future<void> open(WidgetTester tester, SubmissionDetail detail) async {
      useTallViewport(tester, width: 400, height: 4000);
      when(() => repo.getSubmission(any())).thenAnswer((_) async => detail);
      await pumpBn(
        tester,
        SubmissionDetailPage(id: '9', repository: repo, reasonSuggestions: () async => const ['ছবি স্পষ্ট নয়']),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('returns an application with a reason and the parts to correct', (tester) async {
      when(() => repo.rejectSubmission(any(), any(), any())).thenThrow(_server);
      await open(tester, _detail());

      await tester.tap(find.text(bn.adminSubmissionDetailReturnButton).last);
      await tester.pumpAndSettle();
      expect(find.text(bn.adminSubmissionDetailReturnModalMessage('রহিম উদ্দিন')), findsOneWidget);
      await tester.tap(find.byKey(const Key('cf_signature')));
      await tester.tap(find.byKey(const Key('cf_photo')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(bn.adminSubmissionDetailReturnModalConfirm));
      await tester.pumpAndSettle();

      expect(find.text(bn.adminSubmissionDetailReturnModalReasonRequired), findsOneWidget);
      verifyNever(() => repo.rejectSubmission(any(), any(), any()));

      await tester.enterText(find.byType(TextField), 'ছবি দিন');
      await tester.tap(find.text(bn.adminSubmissionDetailReturnModalConfirm));
      await tester.pumpAndSettle();

      // Canonical order, whatever was ticked first.
      verify(() => repo.rejectSubmission('9', 'ছবি দিন', const [CorrectionField.photo, CorrectionField.signature]))
          .called(1);
      expect(find.text('ছবি দিন'), findsOneWidget, reason: 'a failure keeps the dialog and its text');
      expect(find.textContaining('Traceback'), findsNothing);
    });

    testWidgets('the approval says who, how many properties and how much', (tester) async {
      await open(tester, _detail());

      await tester.tap(find.text(bn.adminSubmissionDetailApproveButton).last);
      await tester.pumpAndSettle();

      final message = find.textContaining(bn.adminSubmissionDetailApproveSummaryOutcome);
      expect(message, findsOneWidget);
      expect(find.textContaining('১,৫০০'), findsWidgets);
    });

    testWidgets('shows review rounds and the resubmission count', (tester) async {
      await open(tester, _detail(resubmissions: 2));

      expect(find.text(bn.applicationAdminHistoryTitle), findsOneWidget);
      expect(find.text(bn.applicationAdminResubmittedTimes('২')), findsOneWidget);
      expect(find.textContaining('ছবি স্পষ্ট নয়'), findsOneWidget);
      expect(find.text(bn.applicationAdminResendLogin), findsNothing);
    });

    testWidgets('a failed history says so and leaves the application readable', (tester) async {
      when(() => repo.reviewHistory(any())).thenThrow(_server);
      await open(tester, _detail());

      expect(find.text(bn.applicationAdminHistoryLoadFailed), findsOneWidget);
      expect(find.text('রহিম উদ্দিন'), findsWidgets);
    });

    testWidgets('a rejection that was not mailed stays here and reads the rounds again', (tester) async {
      when(() => repo.rejectSubmission(any(), any(), any())).thenAnswer((_) async => false);
      await open(tester, _detail());

      await tester.tap(find.text(bn.adminSubmissionDetailReturnButton).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ছবি স্পষ্ট নয়').last);
      await tester.tap(find.text(bn.adminSubmissionDetailReturnModalConfirm));
      await tester.pumpAndSettle();

      expect(find.text(bn.adminSubmissionDetailNotNotified), findsOneWidget);
      expect(find.text(bn.adminSubmissionDetailApproveButton), findsNothing);
      verify(() => repo.reviewHistory('9')).called(2);
    });

    testWidgets('sends the login again to a rejected applicant', (tester) async {
      var sent = false;
      when(() => repo.resendApplicantLogin(any())).thenAnswer((_) async => sent);
      await open(tester, _detail(status: 'rejected', reason: 'কারণ', notification: 'sent'));

      await tester.tap(find.text(bn.applicationAdminResendLogin));
      await tester.pumpAndSettle();
      expect(find.text(bn.applicationAdminLoginResendFailed), findsOneWidget);

      sent = true;
      await tester.tap(find.text(bn.applicationAdminResendLogin));
      await tester.pumpAndSettle();
      expect(find.text(bn.applicationAdminLoginResent), findsOneWidget);
      expect(find.text(bn.applicationAdminLoginResendFailed), findsNothing);
    });

    testWidgets('a member with an id keeps the login: no resend', (tester) async {
      await open(tester, _detail(status: 'rejected', reason: 'কারণ', memberCode: 'UK-1'));

      expect(find.text(bn.applicationAdminResendLogin), findsNothing);
    });

    testWidgets('offers to notify again when the stored status says it failed', (tester) async {
      await open(tester, _detail(status: 'rejected', reason: 'কারণ', notification: 'failed'));

      expect(find.text(bn.adminSubmissionDetailNotNotified), findsOneWidget);
      expect(find.text(bn.adminSubmissionDetailResendButton), findsOneWidget);
    });

    testWidgets('shows the signature as a picture, the total and the account', (tester) async {
      await open(tester, _detail(signature: _signature, account: 'bKash 017'));

      expect(find.textContaining('base64'), findsNothing);
      expect(find.byKey(const Key('submissionSignature')), findsOneWidget);
      expect(find.text('bKash 017'), findsOneWidget);
      expect(find.text(bn.adminSubmissionDetailFeeTotal), findsOneWidget);
    });

    testWidgets('no total when a fee is not a number', (tester) async {
      await open(tester, _detail(admissionFee: 'মওকুফ'));

      expect(find.text(bn.adminSubmissionDetailFeeTotal), findsNothing);
    });
  });
}
