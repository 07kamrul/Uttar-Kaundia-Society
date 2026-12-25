import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/auth/session.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/router/app_router.dart';
import 'package:kaundia_app/core/router/guards.dart';

void main() {
  group('payment ledger routes are finance-gated', () {
    for (final route in ['/installments-management', '/picnic-payments']) {
      test('$route requires manage_finance', () {
        expect(requiredPermissionFor(route), ['manage_finance']);
      });
    }

    test('member directory stays on member.view_all', () {
      expect(requiredPermissionFor('/members/12'), ['member.view_all']);
    });
  });

  group('merged payments redirect (pay_merged_page on)', () {
    test('old payment routes go to /payments with the kind', () {
      expect(mergedPaymentsRedirect('/installments'), '/payments?kind=installment');
      expect(mergedPaymentsRedirect('/cost-shares'), '/payments?kind=cost_share');
      expect(mergedPaymentsRedirect('/picnic-payment'), '/payments?kind=other_fee&fee=picnic');
    });

    test('a pay link still opens the pay form on the merged page', () {
      expect(mergedPaymentsRedirect('/installments?pay=1'), '/payments?kind=installment&pay=1');
      expect(mergedPaymentsRedirect('/other-fees?type=picnic&pay=1'), '/payments?kind=other_fee&fee=picnic&pay=1');
    });

    test('other routes are untouched', () {
      expect(mergedPaymentsRedirect('/payments?kind=installment'), isNull);
      expect(mergedPaymentsRedirect('/installments-management'), isNull);
      expect(mergedPaymentsRedirect('/dashboard'), isNull);
    });
  });

  group('new member hubs', () {
    test('/payments and /my-land need the member permission', () {
      expect(requiredPermissionFor('/payments?kind=installment'), ['profile.view_own']);
      expect(requiredPermissionFor('/my-land'), ['profile.view_own']);
    });
  });

  group('other fees routing', () {
    Session session(String role, [Set<String> perms = const {}]) =>
        Session(accessToken: 't', role: role, permissions: perms);

    test('merged redirect keeps the preselected type', () {
      expect(mergedPaymentsRedirect('/other-fees'), '/payments?kind=other_fee');
      expect(mergedPaymentsRedirect('/other-fees?type=picnic'), '/payments?kind=other_fee&fee=picnic');
    });

    test('members may open /other-fees', () {
      expect(memberPaymentRoleRedirect(session('member'), '/other-fees?type=picnic'), isNull);
    });

    test('fee managers go to fee settings, other roles to the dashboard', () {
      expect(memberPaymentRoleRedirect(session('treasurer', {'manage_fee_settings'}), '/other-fees'),
          '/fee-settings');
      expect(memberPaymentRoleRedirect(session('secretary'), '/other-fees'), '/dashboard');
    });

    test('other routes are not role-gated', () {
      expect(memberPaymentRoleRedirect(session('secretary'), '/payments'), isNull);
    });
  });

  Session session(String role, {Set<String> perms = const {}, bool mustChange = false}) =>
      Session(accessToken: 't', role: role, permissions: perms, mustChangePassword: mustChange);

  group('applicants', () {
    test('are sent to their application from every signed-in page', () {
      for (final loc in ['/dashboard', '/members', '/change-password', '/applications']) {
        expect(sessionRedirect(session('applicant'), loc), '/application', reason: loc);
      }
    });

    test('may open their own pages', () {
      for (final loc in ['/application', '/application/edit', '/application/change-password']) {
        expect(sessionRedirect(session('applicant'), loc), isNull, reason: loc);
      }
    });

    test('must replace a temporary password first', () {
      final s = session('applicant', mustChange: true);
      expect(sessionRedirect(s, '/application'), '/application/change-password');
      expect(sessionRedirect(s, '/application/change-password'), isNull);
    });

    test('nobody else may open the application area', () {
      expect(sessionRedirect(session('member', perms: {'profile.view_own'}), '/application'), '/dashboard');
    });

    test('land on their application and ignore a return url', () {
      expect(destinationAfterLogin(session('applicant'), '/members'), '/application');
      expect(destinationAfterLogin(session('applicant', mustChange: true), null), '/application/change-password');
    });
  });

  group('temporary password', () {
    test('blocks members until it is changed', () {
      expect(sessionRedirect(session('member', mustChange: true), '/dashboard'), '/change-password');
      expect(sessionRedirect(session('member', mustChange: true), '/change-password'), isNull);
    });

    test('does not lock out admins, who have no change-password endpoint', () {
      expect(sessionRedirect(session('administrator', mustChange: true), '/dashboard'), isNull);
    });
  });

  test('every signed-in account may read the committee registry', () {
    expect(requiredPermissionFor('/committee-registry'), isNull);
  });

  group('landing tier follows permissions, not role names', () {
    test('super admin, management and member', () {
      expect(session('x', perms: {'manage_roles'}).landingTier, LandingTier.superAdmin);
      expect(session('x', perms: {'manage_finance'}).landingTier, LandingTier.management);
      expect(session('x', perms: {'profile.view_own'}).landingTier, LandingTier.member);
    });
  });
}
