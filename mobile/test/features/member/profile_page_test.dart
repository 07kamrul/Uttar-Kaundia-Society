import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/auth/session.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/storage/app_preferences.dart';
import 'package:kaundia_app/features/member/pages/id_card_page.dart';
import 'package:kaundia_app/features/member/pages/profile_page.dart';
import 'package:kaundia_app/features/settings/settings_bloc.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/flags.dart';
import '../../support/pump_app.dart';

class _MockApi extends Mock implements ApiClient {}

class _MockPrefs extends Mock implements AppPreferences {}

Map<String, dynamic> profileJson({String status = 'approved'}) => {
      'member_id': 'MBR-1',
      'status': status,
      'full_name': 'রহিম উদ্দিন',
      'father_or_husband': 'করিম',
      'mother': 'রহিমা',
      'dob': '1990-01-01',
      'mobile': '+8801712345678',
      'properties': <dynamic>[],
      'nominees': <dynamic>[],
    };

void main() {
  final bn = AppLocalizationsBn();
  late _MockApi api;

  Future<void> open(WidgetTester tester, {required bool fiveAreas, String status = 'approved'}) async {
    await useFlags({'nav_five_areas': fiveAreas});
    addTearDown(sl.reset);
    api = _MockApi();
    when(() => api.getUri(any(), query: any(named: 'query'))).thenAnswer((_) async => <dynamic>[]);
    when(() => api.getUri('/member/me')).thenAnswer((_) async => profileJson(status: status));
    when(() => api.getUri('/member/my-documents')).thenAnswer((_) async => {
          'documents': [
            {'kind': 'photo', 'label': 'member_photo', 'url': '/api/member/my-documents/photo/download'},
          ],
        });
    final prefs = _MockPrefs();
    when(() => prefs.themeMode).thenReturn('system');
    when(() => prefs.language).thenReturn('bn');
    sl
      ..registerSingleton<ApiClient>(api)
      ..registerSingleton<AppPreferences>(prefs)
      ..registerSingleton<SessionManager>(SessionManager()
        ..set(const Session(accessToken: 't', role: 'member', permissions: {'profile.view_own'})));
    useTallViewport(tester, height: 5000);
    await tester.pumpWidget(appWith(BlocProvider(create: (_) => SettingsBloc(), child: const ProfilePage())));
    await tester.pumpAndSettle();
  }

  testWidgets('the profile lists my papers and lets me ask for a correction', (tester) async {
    await open(tester, fiveAreas: true);
    expect(find.text(bn.myDataTitle), findsOneWidget);
    expect(find.text(bn.myDataDocKindsPhoto), findsOneWidget);
    expect(find.byKey(const Key('correctionSubmit')), findsOneWidget);
  });

  testWidgets('with the five areas the profile links to membership and password', (tester) async {
    await open(tester, fiveAreas: true);
    expect(find.widgetWithText(ListTile, bn.navMyMembership), findsOneWidget);
    expect(find.widgetWithText(ListTile, bn.navChangePassword), findsOneWidget);
    expect(find.byKey(const Key('profileLogout')), findsOneWidget);
  });

  testWidgets('an approved member opens the ID card from the profile', (tester) async {
    await open(tester, fiveAreas: true);
    await tester.tap(find.byKey(const Key('profileIdCard')));
    await tester.pumpAndSettle();
    expect(find.byType(IdCardPage), findsOneWidget);
    expect(find.byKey(const Key('idCardFace')), findsOneWidget);
  });

  testWidgets('there is no ID card before the membership is approved', (tester) async {
    await open(tester, fiveAreas: true, status: 'pending');
    expect(find.byKey(const Key('profileIdCard')), findsNothing);
    expect(find.byKey(const Key('profilePay')), findsOneWidget);
  });

  testWidgets('with the old menu those links stay in the menu', (tester) async {
    await open(tester, fiveAreas: false);
    expect(find.widgetWithText(ListTile, bn.navMyMembership), findsNothing);
    expect(find.byKey(const Key('profileLogout')), findsNothing);
  });
}
