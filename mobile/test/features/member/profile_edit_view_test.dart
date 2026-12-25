import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/features/member/data/member_repository.dart';
import 'package:kaundia_app/features/member/presentation/bloc/profile_bloc.dart';
import 'package:kaundia_app/features/member/presentation/widgets/profile_edit_view.dart';

import '../../support/json_api.dart';
import '../../support/pump_app.dart';

const _profile = <String, dynamic>{
  'member_id': 'MBR-1',
  'status': 'approved',
  'full_name': 'রহিম উদ্দিন',
  'father_or_husband': 'করিম',
  'mother': 'রহিমা',
  'dob': '1990-01-01',
  'occupation': 'শিক্ষক',
  'mobile': '+8801712345678',
  'email': 'rahim@example.com',
  'properties': <dynamic>[],
  'nominees': <dynamic>[],
};

void main() {
  late JsonApi api;
  late ProfileBloc bloc;

  Future<void> open(WidgetTester tester) async {
    await sl.reset();
    addTearDown(sl.reset);
    api = JsonApi(
      {'/member/me': _profile, '/member/property-requests': const <dynamic>[]},
      writeAnswers: const {'/member/profile': _profile},
    );
    sl.registerSingleton<ApiClient>(api);
    bloc = ProfileBloc(repository: MemberRepository(apiClient: api));
    addTearDown(bloc.close);
    useTallViewport(tester, height: 5000);
    await tester.pumpWidget(appWith(BlocProvider.value(
      value: bloc,
      child: Scaffold(
        body: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (_, state) =>
              state.editing ? ProfileEditView(profile: state.profile!, state: state) : const Text('view mode'),
        ),
      ),
    )));
    bloc.add(const ProfileLoaded());
    await tester.pumpAndSettle();
    bloc.add(const ProfileEditStarted());
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  testWidgets('opens with the stored values', (tester) async {
    await open(tester);
    expect(find.text('রহিম উদ্দিন'), findsWidgets);
    expect(find.text('শিক্ষক'), findsOneWidget);
    expect(find.text('rahim@example.com'), findsOneWidget);
  });

  testWidgets('a changed name warns of a new review, an email does not', (tester) async {
    await open(tester);
    await tester.enterText(field(bnTexts.memberProfileEmailLabel), 'new@example.com');
    await tester.pumpAndSettle();
    expect(find.text(bnTexts.memberProfileRequeueWarning), findsNothing);
    await tester.enterText(field(bnTexts.memberProfileNameLabel), 'রহিম মিয়া');
    await tester.pumpAndSettle();
    expect(find.text(bnTexts.memberProfileRequeueWarning), findsOneWidget);
  });

  testWidgets('saving sends the changes and returns to the profile', (tester) async {
    await open(tester);
    await tester.enterText(field(bnTexts.memberProfileOccupationLabel), ' চিকিৎসক ');
    await tester.tap(find.text(bnTexts.memberProfileSaveButton));
    await tester.pumpAndSettle();
    final (method, path, body) = api.writes.single;
    expect((method, path), ('PATCH', '/member/profile'));
    expect((body! as Map)['occupation'], 'চিকিৎসক');
    expect(find.text('view mode'), findsOneWidget);
  });

  testWidgets('an invalid phone number is not sent', (tester) async {
    await open(tester);
    final phone = find.descendant(
        of: find.byKey(const ValueKey('profilePhone-mobile')), matching: find.byKey(const Key('phoneFieldNumber')));
    await tester.enterText(phone, '12');
    await tester.tap(find.text(bnTexts.memberProfileSaveButton));
    await tester.pump();
    expect(find.text(bnTexts.memberProfileMobileInvalid), findsWidgets);
    expect(api.writes, isEmpty);
    await tester.pumpAndSettle();
  });

  testWidgets('a failed save keeps what was typed', (tester) async {
    await open(tester);
    api.failWrites = true;
    await tester.enterText(field(bnTexts.memberProfileOccupationLabel), 'চিকিৎসক');
    await tester.tap(find.text(bnTexts.memberProfileSaveButton));
    await tester.pumpAndSettle();
    expect(bloc.state.saveError, isNotNull);
    expect(find.text('চিকিৎসক'), findsOneWidget);
  });

  testWidgets('leaving the neighbour directory is saved', (tester) async {
    await open(tester);
    await tapOn(tester, find.byKey(const ValueKey('neighbourDirectorySwitch')));
    await tester.tap(find.text(bnTexts.memberProfileSaveButton));
    await tester.pumpAndSettle();
    expect((api.writes.single.$3! as Map)['show_in_neighbour_directory'], isFalse);
  });

  testWidgets('cancel sends nothing', (tester) async {
    await open(tester);
    await tester.enterText(field(bnTexts.memberProfileOccupationLabel), 'চিকিৎসক');
    await tester.tap(find.text(bnTexts.memberProfileCancelButton));
    await tester.pumpAndSettle();
    expect(find.text('view mode'), findsOneWidget);
    expect(api.writes, isEmpty);
  });
}
