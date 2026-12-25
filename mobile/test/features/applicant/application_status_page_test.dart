import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/helpline/helpline_repository.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/applicant/data/applicant_repository.dart';
import 'package:kaundia_app/features/applicant/presentation/pages/application_status_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';
import 'applicant_fixtures.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockHelpline extends Mock implements HelplineRepository {}

final _bn = AppLocalizationsBn();

void main() {
  late _MockApiClient api;
  late _MockHelpline helpline;

  setUp(() {
    api = _MockApiClient();
    helpline = _MockHelpline();
    when(() => helpline.load()).thenAnswer((_) async => const Helpline(phone: '01700000000', enabled: true));
  });

  Future<void> pump(WidgetTester tester, {bool justResubmitted = false, VoidCallback? onLogout}) => pumpBn(
        tester,
        ApplicationStatusPage(
          repository: ApplicantRepository(apiClient: api),
          helplineRepository: helpline,
          justResubmitted: justResubmitted,
          onLogout: onLogout,
        ),
      );

  void stub(Map<String, dynamic> json) =>
      when(() => api.getUri('/applicant/application')).thenAnswer((_) async => json);

  testWidgets('returned application: reason, checklist and the correct button', (tester) async {
    stub(applicantJson());
    await pump(tester);
    expect(find.text('রহিম উদ্দিন'), findsOneWidget);
    expect(find.text(_bn.applicationStatusNeedsCorrection), findsOneWidget);
    expect(find.byKey(const Key('fixItem_documents')), findsOneWidget);
    expect(find.byKey(const Key('fixItem_nominees')), findsOneWidget);
    expect(find.byKey(const Key('startCorrection')), findsOneWidget);
    expect(find.text(_bn.applicationHistoryUpcoming), findsOneWidget);
    expect(find.text(_bn.applicationHelpTitle), findsOneWidget);
  });

  testWidgets('resubmitted application is locked and thanks the applicant once', (tester) async {
    stub(applicantJson(canEdit: false, status: 'pending', resubmissionCount: 1));
    await pump(tester, justResubmitted: true);
    expect(find.text(_bn.applicationStatusResubmittedNotice), findsOneWidget);
    expect(find.text(_bn.applicationStatusUnderReviewTitle), findsOneWidget);
    expect(find.byKey(const Key('startCorrection')), findsNothing);
  });

  testWidgets('load failure can be retried', (tester) async {
    when(() => api.getUri('/applicant/application'))
        .thenThrow(const ApiException(type: ApiExceptionType.network));
    await pump(tester);
    expect(find.text(_bn.applicationStatusLoadFailed), findsOneWidget);

    stub(applicantJson());
    await tester.tap(find.text(_bn.commonRetry));
    await tester.pumpAndSettle();
    expect(find.text('রহিম উদ্দিন'), findsOneWidget);
  });

  testWidgets('the applicant can log out', (tester) async {
    var loggedOut = 0;
    stub(applicantJson());
    await pump(tester, onLogout: () => loggedOut++);
    await tester.tap(find.byKey(const Key('applicantLogout')));
    await tester.pumpAndSettle();
    expect(loggedOut, 1);
  });
}
