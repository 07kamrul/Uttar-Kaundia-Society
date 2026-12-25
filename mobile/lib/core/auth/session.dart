import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

/// Authenticated session: role + resolved permission set. Permission-driven UI
/// flows through [can]/[canAny] — never role-name checks in widgets.
class Session extends Equatable {
  const Session({
    required this.accessToken,
    required this.role,
    required this.permissions,
    this.mustChangePassword = false,
  });

  final String accessToken;
  final String role;
  final Set<String> permissions;
  final bool mustChangePassword;

  bool get isMemberTier => role == 'member';

  /// Rejected applicant with the limited login: their application only.
  bool get isApplicant => role == 'applicant';

  /// Mirrors Angular auth.landingTier(): decided by permissions, so custom
  /// roles land in the right area.
  LandingTier get landingTier {
    if (canAny(AppPermissions.superAdminTier)) return LandingTier.superAdmin;
    if (canAny(AppPermissions.managementTier)) return LandingTier.management;
    return LandingTier.member;
  }

  bool can(String permissionKey) => permissions.contains(permissionKey);

  bool canAny(Iterable<String> keys) => keys.any(permissions.contains);

  @override
  List<Object?> get props => [accessToken, role, permissions, mustChangePassword];
}

/// Route-guard / nav-filter permission unions, mirroring Angular app.routes.ts.
class AppPermissions {
  const AppPermissions._();

  static const memberArea = 'profile.view_own';
  static const submissions = 'membership.review';
  static const propertyRequests = 'property.review';
  static const membersViewAll = 'member.view_all';
  static const feeSettings = 'manage_fee_settings';
  static const societyCosts = 'manage_costs';
  static const finance = 'manage_finance';
  static const roadmapManagement = 'manage_roadmap';
  static const configLists = 'manage_system_config';
  static const contentManagement = 'manage_notices';
  static const roles = 'manage_roles';
  static const users = 'manage_users';
  static const auditLog = 'view_audit_log';
  static const resolutionBookManage = 'manage_resolution_book';
  static const meetingManage = 'meeting.manage';
  static const boundaryReview = 'boundary.review';
  static const boundaryManage = 'boundary.manage';
  static const voteRecordManage = 'vote_record.manage';
  static const neighbourView = 'neighbour.view';
  static const committeeRegistryManage = 'committee_registry.manage';

  /// Angular SUPER_ADMIN_AREA_PERMISSIONS.
  static const superAdminTier = <String>[users, roles, auditLog];

  /// Angular MANAGEMENT_AREA_PERMISSIONS.
  static const managementTier = <String>[
    membersViewAll,
    'member.manage',
    'property.view_all',
    propertyRequests,
    submissions,
    'approve_membership',
    'complaint.view_all',
    'complaint.review',
    contentManagement,
    'report.view',
    feeSettings,
    configLists,
    'member.register',
    'member.verify',
    'document.verify',
    'complaint.view_assigned',
    'complaint.process',
    'report.view_operational',
    boundaryReview,
    societyCosts,
    finance,
    roadmapManagement,
  ];

  static const superAdminArea = <String>[roles, users];
  static const managementArea = <String>[
    submissions,
    propertyRequests,
    membersViewAll,
    feeSettings,
    societyCosts,
    finance,
    roadmapManagement,
    configLists,
    contentManagement,
  ];
}
