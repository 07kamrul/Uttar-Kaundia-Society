import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/neighbours/domain/neighbour_entities.dart';
import 'package:kaundia_app/features/neighbours/domain/neighbours_repository.dart';
import 'package:kaundia_app/features/neighbours/presentation/bloc/neighbours_bloc.dart';
import 'package:kaundia_app/features/neighbours/presentation/pages/neighbours_page.dart';
import 'package:kaundia_app/l10n/app_localizations.dart';
import 'package:kaundia_app/shared/utils/external_link_launcher.dart';

import 'neighbours_fixtures.dart';

class _FakeRepo implements NeighboursRepository {
  _FakeRepo(this.result);
  final NeighbourDirectory result;
  final asked = <DagType?>[];
  @override
  Future<NeighbourDirectory> getNeighbours({DagType? dagType}) async {
    asked.add(dagType);
    return result;
  }
}

class _FakeLauncher implements ExternalLinkLauncher {
  _FakeLauncher({this.succeed = true});
  final bool succeed;
  final opened = <Uri>[];
  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return succeed;
  }
}

Widget _harness(NeighbourDirectory d, ExternalLinkLauncher launcher, {NeighboursRepository? repo}) =>
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: NeighboursPage(
        createBloc: () =>
            NeighboursBloc(getNeighbours: GetNeighbours(repo ?? _FakeRepo(d))),
        launcher: launcher,
      ),
    );

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(400, 1600);
    view.devicePixelRatio = 1;
  });
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });

  final data = directory([
    ownGroup('12', same: [rahim], near: [karim])
  ]);

  testWidgets(
      'renders same-dag owner first with labels; hidden contact has no buttons',
      (tester) async {
    await tester.pumpWidget(_harness(data, _FakeLauncher()));
    await tester.pumpAndSettle();

    final rahimY = tester.getTopLeft(find.text(rahim.ownerName)).dy;
    final karimY = tester.getTopLeft(find.text(karim.ownerName)).dy;
    expect(rahimY, lessThan(karimY));
    expect(find.text('On your dag'), findsOneWidget);
    expect(find.text('Adjacent dag'), findsOneWidget);
    expect(find.text('Number kept private'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget,
        reason: 'only the visible contact');
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.textContaining('Your dag: 830'), findsWidgets);
  });

  testWidgets('tapping Call opens tel:+880…', (tester) async {
    final launcher = _FakeLauncher();
    await tester.pumpWidget(_harness(data, launcher));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Call'));
    await tester.pumpAndSettle();
    expect(launcher.opened.single.toString(), 'tel:+8801712345678');
  });

  testWidgets('launcher returning false shows the toast', (tester) async {
    await tester.pumpWidget(_harness(data, _FakeLauncher(succeed: false)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    expect(find.text("WhatsApp couldn't be opened."), findsOneWidget);
  });

  testWidgets('shows the formatted international number with a copy shortcut', (tester) async {
    await tester.pumpWidget(_harness(data, _FakeLauncher()));
    await tester.pumpAndSettle();

    expect(find.text('+880 1712-345678'), findsOneWidget);
    expect(find.byKey(const Key('phoneDisplayCopy')), findsOneWidget);
    expect(find.byKey(const Key('phoneDisplayCall')), findsNothing,
        reason: 'call and WhatsApp stay in the card buttons');
  });

  testWidgets('empty state text when no owners', (tester) async {
    await tester
        .pumpWidget(_harness(directory([ownGroup('12')]), _FakeLauncher()));
    await tester.pumpAndSettle();
    expect(find.text('No registered members were found around your dag'),
        findsOneWidget);
  });

  group('several properties', () {
    const shared = NeighbourOwner(
      ownerName: 'Jamal',
      mobile: '+8801912345678',
      contactHidden: false,
      landQuantity: '3/1',
      rsDag: '৯০০',
      csDag: null,
      position: NeighbourPosition.near,
    );
    final several = directory([
      ownGroup('12', same: [rahim], near: [karim]),
      ownGroup('13', near: [shared]),
    ]);

    testWidgets('all properties are listed one below the other', (tester) async {
      await tester.pumpWidget(_harness(several, _FakeLauncher()));
      await tester.pumpAndSettle();
      expect(find.text(rahim.ownerName), findsOneWidget);
      expect(find.text('Jamal'), findsOneWidget);
      expect(find.byKey(const Key('neighbourGroup_12')), findsOneWidget);
      expect(find.byKey(const Key('neighbourGroup_13')), findsOneWidget);
    });

    testWidgets('a share such as 3/1 is shown without a unit', (tester) async {
      await tester.pumpWidget(_harness(several, _FakeLauncher()));
      await tester.pumpAndSettle();
      expect(find.textContaining('3/1', findRichText: true), findsOneWidget);
      expect(find.textContaining(RegExp('3/1 +[a-z]'), findRichText: true), findsNothing);
    });

    testWidgets('search finds by name or dag number in either digit set', (tester) async {
      await tester.pumpWidget(_harness(several, _FakeLauncher()));
      await tester.pumpAndSettle();
      final field = find.byKey(const Key('neighbourSearch'));

      await tester.enterText(field, 'jam');
      await tester.pumpAndSettle();
      expect(find.text('Jamal'), findsOneWidget);
      expect(find.text(rahim.ownerName), findsNothing);
      expect(find.byKey(const Key('neighbourGroup_12')), findsNothing);

      await tester.enterText(field, '900');
      await tester.pumpAndSettle();
      expect(find.text('Jamal'), findsOneWidget);

      await tester.enterText(field, '৮৩০');
      await tester.pumpAndSettle();
      expect(find.text(rahim.ownerName), findsOneWidget);
      expect(find.text('Jamal'), findsNothing);

      await tester.enterText(field, 'zzz');
      await tester.pumpAndSettle();
      expect(find.text("No owners match your search."), findsOneWidget);
    });
  });

  testWidgets('a property without this dag offers the other dag type', (tester) async {
    final repo = _FakeRepo(directory([ownGroup('12', dagNumber: null)]));
    await tester.pumpWidget(_harness(repo.result, _FakeLauncher(), repo: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('switchDag_12')));
    await tester.pumpAndSettle();
    expect(repo.asked, [null, DagType.cs]);
  });
}
