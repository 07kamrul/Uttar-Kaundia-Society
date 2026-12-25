import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/storage/app_preferences.dart';
import 'package:kaundia_app/features/member/presentation/widgets/display_settings_card.dart';
import 'package:kaundia_app/features/settings/settings_bloc.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockPrefs extends Mock implements AppPreferences {}

void main() {
  final bn = AppLocalizationsBn();

  late _MockPrefs prefs;

  Future<void> open(WidgetTester tester) async {
    await sl.reset();
    prefs = _MockPrefs();
    when(() => prefs.themeMode).thenReturn('system');
    when(() => prefs.language).thenReturn('bn');
    when(() => prefs.setThemeMode(any())).thenAnswer((_) async {});
    when(() => prefs.setLanguage(any())).thenAnswer((_) async {});
    sl.registerSingleton<AppPreferences>(prefs);
    addTearDown(sl.reset);
    await pumpBn(tester, BlocProvider(create: (_) => SettingsBloc(), child: const DisplaySettingsCard()));
  }

  Set<String> selected(WidgetTester tester, String label) => tester
      .widget<SegmentedButton<String>>(
          find.ancestor(of: find.text(label), matching: find.byType(SegmentedButton<String>)))
      .selected;

  testWidgets('shows which theme is on and switches straight to another', (tester) async {
    await open(tester);
    expect(find.text(bn.profileDisplay), findsOneWidget);
    expect(selected(tester, bn.themeSystem), {'system'});

    await tester.tap(find.text(bn.themeDark));
    await tester.pumpAndSettle();

    verify(() => prefs.setThemeMode('dark')).called(1);
    expect(selected(tester, bn.themeSystem), {'dark'});
  });

  testWidgets('switches the language', (tester) async {
    await open(tester);
    expect(selected(tester, bn.langBn), {'bn'});

    await tester.tap(find.text(bn.langEn));
    await tester.pumpAndSettle();

    verify(() => prefs.setLanguage('en')).called(1);
  });

  testWidgets('fits a narrow phone with large text', (tester) async {
    await open(tester);
    useTallViewport(tester, width: 320, height: 900);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
