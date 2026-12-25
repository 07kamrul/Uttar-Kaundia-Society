import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/auth/auth_repository.dart';
import 'package:kaundia_app/core/auth/session.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/router/app_router.dart';
import 'package:kaundia_app/core/storage/app_preferences.dart';
import 'package:kaundia_app/features/auth/bloc/auth_bloc.dart';
import 'package:kaundia_app/features/settings/settings_bloc.dart';
import 'package:kaundia_app/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

import 'flags.dart';
import 'pump_app.dart';

class _MockPrefs extends Mock implements AppPreferences {}

class _MockAuthRepo extends Mock implements AuthRepository {}

/// Opens [location] in the app's own router (real guards and menu) as an admin
/// with [permissions]; [api] answers every request.
Future<GoRouter> pumpAppRouter(
  WidgetTester tester,
  String location, {
  required ApiClient api,
  required Set<String> permissions,
  Map<String, bool> flags = const {},
}) async {
  await useFlags(flags);
  addTearDown(sl.reset);
  final prefs = _MockPrefs();
  when(() => prefs.themeMode).thenReturn('system');
  when(() => prefs.language).thenReturn('bn');
  sl
    ..registerSingleton<ApiClient>(api)
    ..registerSingleton<AppPreferences>(prefs)
    ..registerSingleton<SessionManager>(
        SessionManager()..set(Session(accessToken: 't', role: 'admin', permissions: permissions)));
  useTallViewport(tester, width: 400, height: 2400);
  final router = buildRouter()..go(location);
  addTearDown(router.dispose);
  await tester.pumpWidget(MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => SettingsBloc()),
      BlocProvider<AuthBloc>(create: (_) => AuthBloc(repository: _MockAuthRepo())),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: ThemeData(snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating)),
      locale: const Locale('bn'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  ));
  await tester.pumpAndSettle();
  return router;
}
