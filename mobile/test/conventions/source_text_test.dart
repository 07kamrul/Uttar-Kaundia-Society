import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Rules from CONVENTIONS.md that a reviewer cannot see on a screenshot.
Iterable<(String, int, String)> _lines() sync* {
  for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
    final path = file.path;
    if (!path.endsWith('.dart') || path.startsWith('lib/l10n/')) continue;
    final lines = file.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].trimLeft().startsWith('//')) continue;
      yield (path, i + 1, lines[i]);
    }
  }
}

List<String> _offenders(bool Function(String path, String line) test) =>
    [for (final (path, number, line) in _lines()) if (test(path, line)) '$path:$number ${line.trim()}'];

void main() {
  test('money is formatted by taka(), so its digits follow the language', () {
    expect(
      _offenders((path, line) =>
          !path.endsWith('core/format/bn_format.dart') &&
          !path.endsWith('domain/finance_entities.dart') &&
          RegExp(r"৳ ?\$|enInGrouped|NumberFormat\.|formatTaka\w*\([^,]*(, 'en')?\)$").hasMatch(line)),
      isEmpty,
    );
  });

  test('labels come from the ARB files, not from bn/en pairs in the code', () {
    expect(
      _offenders((path, line) =>
          RegExp(r"\bt\($|\bt\('[^']*[\u0980-\u09FF]").hasMatch(line) ||
          RegExp(r"label: '[\u0980-\u09FF]|\} শতাংশ|'দাগ |\? 'যৌথ' : 'একক'").hasMatch(line)),
      isEmpty,
    );
  });

  test('shown dates come from bn_format, not from an English DateFormat', () {
    expect(
      _offenders((path, line) =>
          RegExp(r"DateFormat[.(]").hasMatch(line) && !RegExp(r"DateFormat\('(yyyy-MM-dd|HH:mm)'\)\.format\((parsed|picked)\)").hasMatch(line)),
      isEmpty,
    );
  });

  test('counts put into a text go through bnNumber', () {
    final rawCount = RegExp(r'\b(loc|l|l10n|_l)\.\w+\((\w+\.)*(total|count|done|length|percent|\w+Count)\b!?[,)]');
    final barePercent = RegExp(r"'\$\{[\w.]*(percent|done|page)\}[%/ ]");
    expect(
      _offenders((path, line) =>
          !line.contains('bulk') && // already text there
          !line.contains('ActParticipants') &&
          !line.contains("bnNumber('") &&
          (rawCount.hasMatch(line) || barePercent.hasMatch(line))),
      isEmpty,
    );
  });

  test('pull to refresh is told what loading looks like, not what settled looks like', () {
    expect(_offenders((path, line) => RegExp(r'whileLoading: \(\w+\) => !').hasMatch(line)), isEmpty);
  });
}
