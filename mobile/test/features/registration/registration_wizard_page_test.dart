import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/features/registration/data/geo_repository.dart';
import 'package:kaundia_app/features/registration/data/registration_draft_service.dart';
import 'package:kaundia_app/features/registration/domain/registration_form.dart';
import 'package:kaundia_app/features/registration/domain/submission_error_mapper.dart';
import 'package:kaundia_app/features/registration/presentation/bloc/registration_bloc.dart';
import 'package:kaundia_app/features/registration/presentation/pages/registration_page.dart';
import 'package:kaundia_app/features/registration/presentation/widgets/registration_inputs.dart';
import 'package:kaundia_app/l10n/app_localizations.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:kaundia_app/shared/widgets/widgets.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/flags.dart';
import '../../support/pump_app.dart';
import 'registration_bloc_test.dart';

final _bn = AppLocalizationsBn();

const _nominee = Nominee(name: 'করিম', relation: 'ভাই', mobile: '+8801912345678', address: 'কাউন্দিয়া');

void main() {
  late RegistrationBloc bloc;
  late MockAppPreferences prefs;

  Future<void> open(WidgetTester tester, RegistrationState state) async {
    await useFlags(const {});
    useTallViewport(tester);
    prefs = MockAppPreferences();
    when(() => prefs.setRegistrationDraft(any())).thenAnswer((_) async {});
    when(prefs.clearRegistrationDraft).thenAnswer((_) async {});
    bloc = RegistrationBloc(
      registrationRepository: MockRegistrationRepository(),
      feeRepository: MockFeeRepository(),
      geoRepository: MockGeoRepository(),
      configListRepository: MockConfigListRepository(),
      draftService: RegistrationDraftService(preferences: prefs),
    );
    addTearDown(bloc.close);
    bloc.emit(state);
    final router = GoRouter(initialLocation: '/register', routes: [
      GoRoute(path: '/', builder: (_, __) => const Text('start page')),
      GoRoute(path: '/login', builder: (_, __) => const Text('login page')),
      GoRoute(path: '/register', builder: (_, __) => RegistrationWizardView(bloc: bloc)),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(
      locale: const Locale('bn'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ));
    await tester.pumpAndSettle();
  }

  RegistrationState at(int step, {RegistrationForm? form}) =>
      submitReadyState().copyWith(
        currentStep: step,
        form: form,
        geoData: GeoData(divisions: const [], districts: const [], upazilas: const []),
      );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Lets the delayed draft save run, so no timer outlives the test.
  Future<void> settleDraft(WidgetTester tester) => tester.pump(const Duration(seconds: 2));

  group('registration wizard', () {
    testWidgets('waits with a placeholder until the form is ready', (tester) async {
      await open(tester, at(1));
      bloc.emit(const RegistrationState());
      await tester.pump();
      await tester.pump();
      expect(find.byType(SkeletonLoader), findsOneWidget);
      expect(find.text(_bn.registrationNavNext), findsNothing);
    });

    testWidgets('starts with the name of the society and no way back', (tester) async {
      await open(tester, at(1));
      expect(find.text(_bn.registrationHeaderOrgName), findsOneWidget);
      expect(find.text(_bn.registrationNavNext), findsOneWidget);
      expect(find.text(_bn.registrationNavPrevious), findsNothing);
    });

    testWidgets('a stored address name that is no longer listed stays readable', (tester) async {
      const old = AddressDetail(house: '1', division: 'পুরনো বিভাগ', district: 'পুরনো জেলা', upazila: 'পুরনো থানা');
      await open(tester, at(1, form: validForm().copyWith(currentAddress: old)));
      expect(tester.takeException(), isNull);
      for (final name in [old.division, old.district, old.upazila]) {
        expect(find.text(name), findsOneWidget);
      }
    });

    testWidgets('every step opens, and previous leads back', (tester) async {
      await open(tester, at(2));
      for (final step in [3, 4, 5, 6]) {
        bloc.emit(at(step));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'step $step');
        expect(find.text(_bn.registrationHeaderOrgName), findsNothing);
      }
      expect(find.text(_bn.registrationNavSubmit), findsOneWidget);
      await tap(tester, find.text(_bn.registrationNavPrevious));
      expect(bloc.state.currentStep, 5);
      await settleDraft(tester);
    });

    testWidgets('next says what is missing and stays on the step', (tester) async {
      await open(tester, at(3, form: const RegistrationForm(nominees: [Nominee()])));
      await tap(tester, find.text(_bn.registrationNavNext));
      expect(bloc.state.currentStep, 3);
      expect(bloc.state.stepErrors, isNotEmpty);
      await settleDraft(tester);
    });

    testWidgets('the review counts the properties in Bangla digits', (tester) async {
      await open(tester, at(6, form: validForm(properties: 2)));
      expect(find.text('২'), findsOneWidget);
      expect(find.textContaining('#২'), findsOneWidget);
    });

    testWidgets('the number of joint owners can be typed in Bangla', (tester) async {
      final joint = validForm().properties.single.copyWith(ownership: OwnershipType.joint);
      await open(tester, at(2, form: validForm().copyWith(properties: [joint])));
      final box = find.byWidgetPredicate(
          (w) => w is RegTextField && w.label == _bn.registrationPropertyJointOwnerCountLabel);
      await tester.enterText(find.descendant(of: box, matching: find.byType(TextField)), '৩');
      await tester.pumpAndSettle();
      expect(bloc.state.form.properties.single.jointOwnerCount, 3);
      await settleDraft(tester);
    });

    testWidgets('a restored draft can be kept or thrown away', (tester) async {
      await open(tester, at(3).copyWith(draftRestored: true, draftLastSaved: '2026-12-25T10:00:00'));
      expect(find.text(_bn.registrationDraftDraftRestoredToast), findsOneWidget);
      await tap(tester, find.text(_bn.registrationDraftDiscardDraft));
      await tap(tester, find.text(_bn.commonCancel));
      expect(bloc.state.form.urgentContactName, 'Urgent');

      await tap(tester, find.text(_bn.registrationDraftDiscardDraft));
      await tap(tester, find.text(_bn.commonConfirmAction));
      expect(tester.takeException(), isNull);
      expect(bloc.state.form.urgentContactName, isEmpty);
      expect(bloc.state.currentStep, 1);
      expect(find.text(_bn.registrationDraftDraftRestoredToast), findsNothing);
      expect(find.text(_bn.registrationDraftDraftSaved), findsNothing, reason: 'nothing is saved any more');
      verify(() => prefs.clearRegistrationDraft()).called(1);
    });

    testWidgets('closing the draft notice keeps the form', (tester) async {
      await open(tester, at(3).copyWith(draftRestored: true));
      await tap(tester, find.byTooltip(_bn.commonClose));
      expect(find.text(_bn.registrationDraftDraftRestoredToast), findsNothing);
      expect(bloc.state.form.urgentContactName, 'Urgent');
    });

    testWidgets('success shows the reference and OK leads home', (tester) async {
      await open(tester, at(6));
      bloc.emit(bloc.state.copyWith(submitStatus: SubmitStatus.success, successId: 'REG-41'));
      await tester.pumpAndSettle();
      expect(find.text(_bn.registrationConfirmationTitle), findsOneWidget);
      expect(find.textContaining('REG-41', findRichText: true), findsOneWidget);
      await tap(tester, find.text(_bn.registrationConfirmationOkButton));
      expect(find.text('start page'), findsOneWidget);
    });

    testWidgets('an approved member is sent to the login', (tester) async {
      await open(tester, at(6));
      bloc.emit(bloc.state.copyWith(
          submitStatus: SubmitStatus.duplicate, duplicateKind: DuplicateSubmissionKind.alreadyRegistered));
      await tester.pumpAndSettle();
      expect(find.text(_bn.registrationSubmitDuplicateApproved), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, _bn.navLogin));
      expect(find.text('login page'), findsOneWidget);
    });

    testWidgets('a waiting application keeps the form open', (tester) async {
      await open(tester, at(6));
      bloc.emit(bloc.state.copyWith(
          submitStatus: SubmitStatus.duplicate, duplicateKind: DuplicateSubmissionKind.applicationPending));
      await tester.pumpAndSettle();
      expect(find.text(_bn.registrationSubmitDuplicatePending), findsOneWidget);
      await tap(tester, find.text(_bn.registrationConfirmationOkButton));
      expect(find.text(_bn.registrationNavSubmit), findsOneWidget);
    });

    testWidgets('a refused submission lists the reasons', (tester) async {
      await open(tester, at(6));
      bloc.emit(bloc.state.copyWith(
          submitStatus: SubmitStatus.failure, submitErrors: [SubmitErrorItem.field('mobile', 'invalid')]));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(_bn.registrationNavSubmit), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('contact step', () {
    RegistrationForm people(int count) =>
        validForm().copyWith(nominees: [for (var i = 0; i < count; i++) _nominee]);

    testWidgets('numbers the nominees in Bangla', (tester) async {
      await open(tester, at(3, form: people(2)));
      expect(find.text(_bn.registrationNomineeNomineeNumberTitle('১')), findsOneWidget);
      expect(find.text(_bn.registrationNomineeNomineeNumberTitle('২')), findsOneWidget);
    });

    testWidgets('asks before removing a nominee, and names which one', (tester) async {
      await open(tester, at(3, form: people(2)));
      await tap(tester, find.byTooltip(_bn.registrationNomineeRemove));
      expect(
          find.descendant(
              of: find.byType(AlertDialog), matching: find.text(_bn.registrationNomineeNomineeNumberTitle('২'))),
          findsOneWidget);
      await tap(tester, find.text(_bn.commonCancel));
      expect(bloc.state.form.nominees, hasLength(2));
      await tap(tester, find.byTooltip(_bn.registrationNomineeRemove));
      await tap(tester, find.widgetWithText(FilledButton, _bn.registrationNomineeRemove));
      expect(bloc.state.form.nominees, hasLength(1));
      await settleDraft(tester);
    });

    testWidgets('takes up to five nominees', (tester) async {
      await open(tester, at(3, form: people(4)));
      await tap(tester, find.text(_bn.registrationNomineeAddMore));
      expect(bloc.state.form.nominees, hasLength(5));
      expect(find.text(_bn.registrationNomineeAddMore), findsNothing);
      await settleDraft(tester);
    });

    testWidgets('the first nominee can copy the urgent contact', (tester) async {
      await open(tester, at(3, form: people(1)));
      await tap(tester, find.text(_bn.registrationNomineeSameAsUrgentContactLabel));
      expect(bloc.state.form.nominees.first.name, 'Urgent');
      expect(bloc.state.form.nominees.first.mobile, '+8801812345678');
      await settleDraft(tester);
    });

    testWidgets('typed names and addresses reach the form', (tester) async {
      await open(tester, at(3, form: people(1)));
      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(8), reason: 'four of the urgent contact, four of the nominee');
      await tester.enterText(fields.at(0), 'সালমা');
      await tester.enterText(fields.at(1), 'বোন');
      await tester.enterText(fields.at(3), 'ঢাকা');
      await tester.enterText(fields.at(4), 'হাসান');
      await tester.enterText(fields.at(5), 'ছেলে');
      await tester.enterText(fields.at(7), 'সাভার');
      await tester.pumpAndSettle();
      final f = bloc.state.form;
      expect((f.urgentContactName, f.urgentContactRelation, f.urgentContactAddress), ('সালমা', 'বোন', 'ঢাকা'));
      final n = f.nominees.first;
      expect((n.name, n.relation, n.address), ('হাসান', 'ছেলে', 'সাভার'));
      await settleDraft(tester);
    });
  });
}
