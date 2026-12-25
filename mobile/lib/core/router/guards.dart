import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../auth/session.dart';
import '../di/injector.dart';
import '../feature_flags/feature_flag.dart';
import '../feature_flags/feature_flag_builder.dart';
import '../navigation/nav_items.dart';

/// go_router redirect guard, mirroring Angular authGuard + permissionGuard:
/// - unauthenticated access to guarded routes -> /login (remembering returnUrl)
/// - applicant -> their own /application area only
/// - member with must_change_password -> /change-password
/// - insufficient permission -> /403
String? appRedirect(BuildContext context, GoRouterState state) {
  final session = sl<SessionManager>().session;
  final loc = state.uri.toString();
  // Path only: `/login?returnUrl=...` must count as public, or it redirects
  // to itself for ever.
  final path = state.uri.path;
  final isPublic = _publicPrefixes.any((p) => path == p || path.startsWith('$p/'));

  if (session == null) {
    if (isPublic) return null;
    return '/login?returnUrl=${Uri.encodeComponent(loc)}';
  }
  if (!isPublic) {
    final redirect = sessionRedirect(session, loc);
    if (redirect != null) return redirect;
  }

  if (flagEnabled(FeatureFlag.payMergedPage)) {
    final merged = mergedPaymentsRedirect(loc);
    if (merged != null) return merged;
  }

  final memberPaymentRedirect = memberPaymentRoleRedirect(session, loc);
  if (memberPaymentRedirect != null) return memberPaymentRedirect;

  final required = _requiredPermissionFor(loc);
  if (required != null && !session.canAny(required)) return '/403';
  return null;
}

const applicantHome = '/application';
const applicantEdit = '/application/edit';
const applicantChangePassword = '/application/change-password';

/// Role-based redirect for signed-in pages (Angular authGuard + the applicant
/// roleGuard); null when the account may continue to the permission check.
@visibleForTesting
String? sessionRedirect(Session session, String loc) {
  final path = loc.split('?').first;
  final inApplicantArea = path == applicantHome || path.startsWith('$applicantHome/');
  if (session.isApplicant) {
    if (session.mustChangePassword) {
      return path == applicantChangePassword ? null : applicantChangePassword;
    }
    return inApplicantArea ? null : applicantHome;
  }
  if (inApplicantArea) return landingRoute(session);
  // Admins are exempt: the backend has no admin change-password endpoint, so
  // blocking them would lock the account.
  if (session.mustChangePassword && session.isMemberTier && path != '/change-password') {
    return '/change-password';
  }
  return null;
}

/// With pay_merged_page on, the three old payment routes land on /payments.
/// Mirrors Angular `payMergedRedirect(kind)` (`?type=picnic` becomes
/// `?kind=other_fee&fee=picnic`). Null for every other route.
@visibleForTesting
String? mergedPaymentsRedirect(String loc) {
  final path = loc.split('?').first;
  final target = switch (path) {
    '/installments' => '/payments?kind=installment',
    '/cost-shares' => '/payments?kind=cost_share',
    '/picnic-payment' => '/payments?kind=other_fee&fee=picnic',
    '/other-fees' => _otherFeesMergedRedirect(loc),
    _ => null,
  };
  final isPayLink = Uri.tryParse(loc)?.queryParameters['pay'] == '1';
  return target != null && isPayLink ? '$target&pay=1' : target;
}

/// `/other-fees?type=x` keeps the preselected fee as `fee=x`.
String _otherFeesMergedRedirect(String loc) {
  final type = Uri.tryParse(loc)?.queryParameters['type'];
  if (type == null || type.isEmpty) return '/payments?kind=other_fee';
  return '/payments?kind=other_fee&fee=${Uri.encodeQueryComponent(type)}';
}

const _publicPrefixes = [
  '/',
  '/register',
  '/login',
  '/forgot-password',
  '/reset-password',
  '/notices',
  '/events',
  '/403',
];

const _areaPermissions = <String, List<String>>{
  '/installments-management': ['manage_finance'],
  '/fees-management': ['manage_finance'],
  '/picnic-payments': ['manage_finance'],
  '/fee-settings': ['manage_fee_settings'],
  '/payment-accounts': ['manage_payment_accounts'],
  '/society-costs': ['manage_costs'],
  '/finance-management': ['manage_finance'],
  '/payment-verifications': ['manage_finance'],
  '/roadmap-management': ['manage_roadmap'],
  '/config-lists': ['manage_system_config'],
  '/notices-management': ['manage_notices'],
  // Batch 5 console pages (same permissions as the Angular routes).
  '/applications': ['membership.review', 'membership_application.manage'],
  '/membership-review': ['membership_application.manage'],
  '/membership-governance': [
    'member_waiver.manage',
    'member_suspension.manage',
    'membership_appeal.manage',
  ],
  '/complaints-admin': ['complaint.manage', 'complaint.investigate'],
  '/elections-admin': ['election.manage'],
  '/amendments-admin': ['amendment.manage'],
  '/notices-events': ['manage_notices'],
  '/phone-fixes': ['member.manage'],
  '/advanced/cache': ['manage_system_config'],
  '/advanced/login-readiness': ['manage_system_config'],
  '/events-management': ['manage_notices'],
  '/roles': ['manage_roles', 'manage_users'],
  '/audit-log': ['view_audit_log'],
  '/property-requests': ['property.review'],
  '/neighbours': [AppPermissions.neighbourView],
  // Governance pages (same permissions as the Angular route guards).
  '/elections': ['election.vote', 'election.candidate'],
  '/petitions': ['petition.create'],
  '/welfare-fund': ['welfare_fund.apply'],
  '/amendments': ['amendment.propose', 'service_standard.view'],
  '/service-standard': ['service_standard.view'],
  '/complaints/land-protection': ['land_complaint.create'],
  // Governance registers (same permissions as the Angular route guards).
  '/fund-controls': ['fund.manage', 'signatory.manage', 'audit_report.manage', 'welfare_fund.review'],
  '/plot-boundaries': ['boundary.review'],
  '/asset-register': ['asset_register.manage'],
  '/welfare-activities': ['welfare_activity.manage'],
};

/// Prefix-matched areas (list + detail routes).
const _areaPrefixPermissions = <String, List<String>>{
  '/submissions': ['membership.review'],
  '/members': ['member.view_all'],
  // Includes /plot-map/draw (boundary editor) so it is not login-only.
  '/plot-map': ['boundary.view'],
  '/resolution-book/add': ['manage_resolution_book'],
  '/resolution-book/edit': ['manage_resolution_book'],
};

/// Member-area pages require profile.view_own (permissionGuard in Angular).
const _memberPages = [
  '/profile',
  AppNav.membershipRoute,
  '/installments',
  '/cost-shares',
  '/payments',
  '/complaints',
  '/my-land',
  '/property-requests/new',
  '/picnic-payment',
  '/other-fees',
];

/// Permissions required to open [loc]; null when the route is unguarded.
@visibleForTesting
List<String>? requiredPermissionFor(String loc) => _requiredPermissionFor(loc);

List<String>? _requiredPermissionFor(String loc) {
  final path = loc.split('?').first;
  if (_memberPages.contains(path) ||
      (path.startsWith('/property-requests/') && path.endsWith('/edit'))) {
    return [AppNav.memberAreaPermission];
  }
  final exact = _areaPermissions[path];
  if (exact != null) return exact;
  for (final entry in _areaPrefixPermissions.entries) {
    if (path == entry.key || path.startsWith('${entry.key}/')) return entry.value;
  }
  return null;
}

/// Mirrors Angular `roleGuard(MEMBER_PAYMENT_ROLES)` on /other-fees: only
/// member-tier payers see the form; fee managers go to /fee-settings and
/// everyone else to the dashboard. Null when access is allowed.
@visibleForTesting
String? memberPaymentRoleRedirect(Session session, String loc) {
  if (loc.split('?').first != '/other-fees' || session.isMemberTier) return null;
  return landingRoute(session);
}

/// Landing route after login, mirroring Angular roleGuard: fee managers ->
/// /fee-settings, everyone else -> the dashboard (which itself switches by tier).
String landingRoute(Session session) {
  const feeManagerPermissions = ['manage_fee_settings'];
  if (session.canAny(feeManagerPermissions)) return '/fee-settings';
  return '/dashboard';
}
