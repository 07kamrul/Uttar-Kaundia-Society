import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/auth/auth_repository.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/auth/bloc/auth_bloc.dart';
import 'package:kaundia_app/features/auth/pages/forgot_password_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/json_api.dart';
import '../../support/pump_app.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repo;

  Future<void> send(WidgetTester tester, String identifier) async {
    await pumpBn(
      tester,
      BlocProvider(create: (_) => AuthBloc(repository: repo), child: const ForgotPasswordPage()),
    );
    await tester.enterText(find.byType(TextField), identifier);
    await tester.tap(find.text(bnTexts.authForgotPasswordSubmitButton));
    await tester.pumpAndSettle();
  }

  setUp(() => repo = _MockAuthRepository());

  testWidgets('asks for the link and says it is on its way', (tester) async {
    when(() => repo.forgotPassword(any())).thenAnswer((_) async {});
    await send(tester, '  Rahim@Example.com ');
    verify(() => repo.forgotPassword('rahim@example.com')).called(1);
    expect(find.text(bnTexts.authForgotPasswordSentMessage), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('sends nothing without a name or email', (tester) async {
    await send(tester, '  ');
    expect(find.text(bnTexts.authForgotPasswordIdentifierRequiredError), findsOneWidget);
    verifyNever(() => repo.forgotPassword(any()));
  });

  testWidgets('a failed request says so and keeps the form', (tester) async {
    when(() => repo.forgotPassword(any())).thenThrow(const ApiException(type: ApiExceptionType.network));
    await send(tester, 'rahim');
    expect(find.text(bnTexts.authForgotPasswordErrorsRequestFailed), findsOneWidget);
    expect(find.text('rahim'), findsOneWidget);
  });
}
