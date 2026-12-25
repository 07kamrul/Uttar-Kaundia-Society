import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/theme/app_theme.dart';
import 'package:kaundia_app/shared/widgets/widgets.dart';

import '../../support/pump_app.dart';

/// WCAG 2.x contrast ratio.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

const _bodyText = 4.5;

void main() {
  final themes = {'light': AppTheme.light(), 'dark': AppTheme.dark()};

  test('light theme uses the stitch v3 palette of the web', () {
    final c = AppTheme.light().colorScheme;
    expect(c.primary, const Color(0xFF00331E));
    expect(c.primaryContainer, const Color(0xFFCFE5D5));
    expect(c.secondary, const Color(0xFF765A0A));
    expect(c.error, const Color(0xFFBA1A1A));
    expect(AppTheme.light().scaffoldBackgroundColor, const Color(0xFFF9FAF6));
  });

  test('dark theme uses the v3 dark palette', () {
    final c = AppTheme.dark().colorScheme;
    expect(c.primary, const Color(0xFF9DD2B2));
    expect(c.onPrimary, const Color(0xFF003822));
    expect(c.surface, const Color(0xFF191C1A));
  });

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    final c = theme.colorScheme;
    final t = theme.extension<AppTones>()!;
    test('$name: every text and background pair is readable', () {
      final pairs = <String, (Color, Color)>{
        'primary button': (c.onPrimary, c.primary),
        'primary on card': (c.primary, c.surface),
        'primary on page': (c.primary, theme.scaffoldBackgroundColor),
        'secondary': (c.onSecondary, c.secondary),
        'error button': (c.onError, c.error),
        'error on card': (c.error, c.surface),
        'body': (c.onSurface, c.surface),
        'muted on card': (c.onSurfaceVariant, c.surface),
        'muted on page': (c.onSurfaceVariant, theme.scaffoldBackgroundColor),
        'primary container': (c.onPrimaryContainer, c.primaryContainer),
        'secondary container': (c.onSecondaryContainer, c.secondaryContainer),
        'app bar': (theme.appBarTheme.foregroundColor!, theme.appBarTheme.backgroundColor!),
        for (final (tone, label) in [(t.success, 'success'), (t.warning, 'warning'), (t.danger, 'danger'), (t.info, 'info')]) ...{
          '$label on card': (tone.color, c.surface),
          '$label pill': (tone.onContainer, tone.container),
        },
        'gold on card': (t.gold, c.surface),
      };
      for (final MapEntry(key: pair, value: (fg, bg)) in pairs.entries) {
        expect(contrast(fg, bg), greaterThanOrEqualTo(_bodyText), reason: '$name $pair');
      }
    });

    test('$name: text uses the bundled Bengali font', () {
      expect(theme.textTheme.bodyMedium?.fontFamily, 'HindSiliguri');
      expect(theme.textTheme.titleLarge?.fontFamily, 'HindSiliguri');
      expect(theme.appBarTheme.titleTextStyle?.fontFamily, 'HindSiliguri');
    });
  }

  test('every font file named in pubspec is bundled, with its licence', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final fonts = RegExp(r'asset: (assets/fonts/\S+)').allMatches(pubspec).map((m) => m[1]!).toList();
    expect(fonts, hasLength(3));
    for (final f in fonts) {
      expect(File(f).existsSync(), isTrue, reason: f);
    }
    expect(File('assets/fonts/OFL.txt').existsSync(), isTrue);
  });

  testWidgets('a status is shown by icon and text, not only by colour', (tester) async {
    await pumpBn(tester, const Scaffold(body: Column(children: [
      StatusBadge(kind: StatusKind.approved, label: 'a'),
      StatusBadge(kind: StatusKind.pending, label: 'p'),
      StatusBadge(kind: StatusKind.rejected, label: 'r'),
    ])));
    final icons = tester.widgetList<Icon>(find.descendant(of: find.byType(StatusBadge), matching: find.byType(Icon)));
    expect(icons.map((i) => i.icon).toSet(), hasLength(3));
  });

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    testWidgets('$name: chips and snack bars use the app font', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(children: [
              const Chip(label: Text('চিপ')),
              TextButton(
                onPressed: () => ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('বার্তা'))),
                child: const Text('দেখান'),
              ),
            ]),
          ),
        ),
      ));
      await tester.tap(find.text('দেখান'));
      await tester.pumpAndSettle();
      for (final text in ['চিপ', 'বার্তা', 'দেখান']) {
        final run = tester.widget<RichText>(find.descendant(of: find.text(text), matching: find.byType(RichText)));
        expect(run.text.style?.fontFamily, 'HindSiliguri', reason: text);
      }
    });

    test('$name: a chosen radio button or checkbox stands out on a card', () {
      final surface = theme.colorScheme.surface;
      const on = {WidgetState.selected};
      expect(contrast(theme.radioTheme.fillColor!.resolve(on)!, surface), greaterThanOrEqualTo(3));
      expect(contrast(theme.radioTheme.fillColor!.resolve({})!, surface), greaterThanOrEqualTo(3));
      final box = theme.checkboxTheme;
      expect(contrast(box.checkColor!.resolve(on)!, box.fillColor!.resolve(on)!), greaterThanOrEqualTo(4.5));
      expect(contrast(box.side!.color, surface), greaterThanOrEqualTo(3));
    });
  }
}
