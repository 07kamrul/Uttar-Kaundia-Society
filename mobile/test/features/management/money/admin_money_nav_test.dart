import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/navigation/nav_items.dart';
import 'package:kaundia_app/core/router/app_router.dart';
import 'package:kaundia_app/core/router/guards.dart';
import 'package:kaundia_app/features/management/pages/fees_management_page.dart';
import 'package:kaundia_app/features/management/pages/payment_accounts_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';

class _FakeContext extends Fake implements BuildContext {}

class _FakeState extends Fake implements GoRouterState {
  _FakeState(String location) : uri = Uri.parse(location);

  @override
  final Uri uri;
}

Iterable<GoRoute> _flatten(List<RouteBase> routes) sync* {
  for (final route in routes) {
    if (route is GoRoute) yield route;
    yield* _flatten(route.routes);
  }
}

/// Route -> the Angular permissionGuard list (management.routes.ts).
const _guards = {
  '/payment-accounts': 'manage_payment_accounts',
  '/fees-management': 'manage_finance',
};

void main() {
  final bn = AppLocalizationsBn();
  final routes = _flatten(buildRouter().configuration.routes).toList();
  GoRoute route(String path) => routes.singleWhere((r) => r.path == path);
  Widget open(String location) =>
      route(Uri.parse(location).path).builder!(_FakeContext(), _FakeState(location));

  List<NavGroup> groups(bool Function(String) can, {bool console = false}) =>
      AppNav.adminGroups(landingTier: LandingTier.management, can: can, adminConsole: console);

  test('both pages are guarded as in Angular', () {
    _guards.forEach((path, permission) => expect(requiredPermissionFor(path), [permission], reason: path));
    expect(requiredPermissionFor('/fees-management?feeType=picnic'), ['manage_finance']);
  });

  test('both routes open their page', () {
    expect(open('/payment-accounts'), isA<PaymentAccountsPage>());
    expect((open('/fees-management') as FeesManagementPage).initialFeeType, isNull);
    expect((open('/fees-management?feeType=picnic') as FeesManagementPage).initialFeeType, 'picnic');
  });

  test('another linked fee type opens a fresh page', () {
    expect(open('/fees-management?feeType=picnic').key, isNot(open('/fees-management').key));
  });

  test('the retired picnic page leads to the fee list with picnic chosen', () async {
    final target = await route('/picnic-payments').redirect!(_FakeContext(), _FakeState('/picnic-payments'));
    expect(target, '/fees-management?feeType=picnic');
  });

  test('the flat and the grouped menu show each page only with its permission', () {
    _guards.forEach((path, permission) {
      for (final console in [false, true]) {
        List<String> shown(String p) =>
            [for (final g in groups((x) => x == p, console: console)) for (final i in g.items) i.route];
        expect(shown(permission), contains(path), reason: '$path, console $console');
        expect(shown('manage_costs'), isNot(contains(path)), reason: '$path, console $console');
      }
      List<String> flat(String p) => AppNav.visibleFor(landingTier: LandingTier.management, can: (x) => x == p)
          .map((i) => i.route)
          .toList();
      expect(flat(permission), contains(path));
      expect(flat('manage_costs'), isNot(contains(path)));
    });
  });

  test('the fee list sits under money, the accounts under settings, with the web names', () {
    final all = groups((_) => true);
    NavItem item(String group, String path) =>
        all.firstWhere((g) => g.labelKey(bn) == group).items.firstWhere((i) => i.route == path);
    expect(item(bn.adminGroupMoney, '/fees-management').labelKey(bn), bn.navFeesManagement);
    expect(item(bn.adminGroupSettings, '/payment-accounts').labelKey(bn), bn.navPaymentAccounts);
  });
}
