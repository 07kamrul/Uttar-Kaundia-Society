import 'package:dio/dio.dart' show ResponseType;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

import 'pump_app.dart';

/// Answers every GET from [answers] (path → JSON) and records the writes.
/// A missing path fails like a lost connection. A write answers with
/// [writeAnswers] for its path, else with an empty map.
class JsonApi extends Mock implements ApiClient {
  JsonApi(this.answers, {this.writeAnswers = const {}});

  final Map<String, Object?> answers;
  final Map<String, Object?> writeAnswers;
  final List<(String method, String path, Object? body)> writes = [];
  bool failWrites = false;

  static const _offline = ApiException(type: ApiExceptionType.network);

  @override
  Future<dynamic> getUri( String path, { Map<String, dynamic>? query, ResponseType responseType = ResponseType.json, }) async {
    final category = query?['category'];
    final key = answers.containsKey('$path?$category') ? '$path?$category' : path;
    if (!answers.containsKey(key)) throw _offline;
    return answers[key];
  }

  Future<dynamic> _write(String method, String path, Object? body) async {
    writes.add((method, path, body));
    if (failWrites) throw _offline;
    return writeAnswers[path] ?? const <String, dynamic>{};
  }

  @override
  Future<dynamic> post(String path, dynamic body, {Map<String, dynamic>? query}) => _write('POST', path, body);
  @override
  Future<dynamic> put(String path, dynamic body, {Map<String, dynamic>? query}) => _write('PUT', path, body);
  @override
  Future<dynamic> patch(String path, dynamic body) => _write('PATCH', path, body);
  @override
  Future<dynamic> delete(String path, [dynamic body]) => _write('DELETE', path, body);
}

/// The Bangla texts, so tests name the label and not its wording.
final AppLocalizations bnTexts = lookupAppLocalizations(const Locale('bn'));

/// Opens [page] in Bangla with [api] behind it.
Future<void> pumpPage(WidgetTester tester, Widget page, JsonApi api) async {
  await sl.reset();
  addTearDown(sl.reset);
  sl.registerSingleton<ApiClient>(api);
  await pumpBn(tester, page);
}

/// Like [pumpPage] for pages that ask the router where they came from. Every
/// other address shows its own path, so a test can see where a tap led.
Future<void> pumpRoutedPage(WidgetTester tester, Widget page, JsonApi api) async {
  await sl.reset();
  addTearDown(sl.reset);
  sl.registerSingleton<ApiClient>(api);
  useTallViewport(tester);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => page),
      GoRoute(path: '/:a', builder: (_, s) => Text(s.uri.path)),
      GoRoute(path: '/:a/:b', builder: (_, s) => Text(s.uri.path)),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      locale: const Locale('bn'),
      theme: ThemeData(snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating)),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
  await tester.pumpAndSettle();
}

/// Scrolls to [finder] and taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
