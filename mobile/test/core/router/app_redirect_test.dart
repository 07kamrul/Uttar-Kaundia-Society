import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/router/guards.dart';

/// The redirect guard inside a real router: a guard that disagrees with itself
/// shows up only here, as a redirect loop.
void main() {
  setUp(() async {
    await sl.reset();
    sl.registerSingleton(SessionManager());
  });
  tearDown(sl.reset);

  Future<GoRouter> open(WidgetTester tester, String location) async {
    final router = GoRouter(
      initialLocation: location,
      redirect: appRedirect,
      routes: [
        GoRoute(path: '/login', builder: (_, s) => Text('login ${s.uri.queryParameters['returnUrl']}')),
        GoRoute(path: '/reset-password', builder: (_, s) => Text('reset ${s.uri.queryParameters['token']}')),
        GoRoute(path: '/payments', builder: (_, __) => const Text('payments')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('a signed-out deep link reaches the login page once, with its return url', (tester) async {
    await open(tester, '/payments?kind=installment');
    expect(find.text('login /payments?kind=installment'), findsOneWidget);
  });

  testWidgets('a password reset link opens without a session', (tester) async {
    await open(tester, '/reset-password?token=abc');
    expect(find.text('reset abc'), findsOneWidget);
  });
}
