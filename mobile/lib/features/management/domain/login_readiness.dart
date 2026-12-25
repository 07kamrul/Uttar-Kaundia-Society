/// GET /admin/login-readiness: what to clear up before login by phone number
/// is switched on.
class LoginReadiness {
  const LoginReadiness({
    required this.phoneLoginEnabled,
    required this.membersWithLogin,
    required this.mobileGroups,
    required this.mobileGroupCount,
    required this.emailGroups,
    required this.unreadableMobiles,
    required this.openPhoneFixes,
  });

  factory LoginReadiness.fromJson(Map<dynamic, dynamic> j) => LoginReadiness(
        phoneLoginEnabled: j['login_by_phone_enabled'] == true,
        membersWithLogin: _int(j['members_with_login']),
        mobileGroups: _groups(j['duplicate_mobile_groups'], 'mobile'),
        mobileGroupCount: _int(j['duplicate_group_count']),
        emailGroups: _groups(j['duplicate_email_groups'], 'email'),
        unreadableMobiles: [
          for (final u in _maps(j['unparseable_mobiles']))
            (memberCode: u['member_id'] as String?, raw: '${u['raw'] ?? ''}'),
        ],
        openPhoneFixes: _int(j['open_phone_fixes']),
      );

  final bool phoneLoginEnabled;
  final int membersWithLogin;
  final List<SharedContactGroup> mobileGroups;

  /// The server's full count; it may list fewer groups than it counted.
  final int mobileGroupCount;
  final List<SharedContactGroup> emailGroups;
  final List<({String? memberCode, String raw})> unreadableMobiles;
  final int openPhoneFixes;

  bool get isClear => mobileGroups.isEmpty && unreadableMobiles.isEmpty && openPhoneFixes == 0;

  static List<SharedContactGroup> _groups(Object? raw, String key) => [
        for (final g in _maps(raw))
          SharedContactGroup(
            contact: '${g[key] ?? ''}',
            isBlocking: g['blocking'] == true,
            members: [for (final m in _maps(g['members'])) SharedContactMember.fromJson(m)],
          ),
      ];
}

/// Members who gave the same mobile number or e-mail address.
class SharedContactGroup {
  const SharedContactGroup({required this.contact, required this.isBlocking, required this.members});

  final String contact;

  /// Two or more of them can log in, so this contact cannot pick one account.
  final bool isBlocking;
  final List<SharedContactMember> members;
}

class SharedContactMember {
  const SharedContactMember({
    required this.memberCode,
    required this.fullName,
    required this.status,
    required this.hasLogin,
  });

  factory SharedContactMember.fromJson(Map<dynamic, dynamic> j) => SharedContactMember(
        memberCode: j['member_id'] as String?,
        fullName: '${j['full_name'] ?? ''}',
        status: '${j['status'] ?? ''}',
        hasLogin: j['has_login'] == true,
      );

  final String? memberCode;
  final String fullName;
  final String status;
  final bool hasLogin;
}

int _int(Object? v) => (v as num?)?.toInt() ?? 0;

Iterable<Map<dynamic, dynamic>> _maps(Object? raw) => (raw as List? ?? const []).whereType<Map>();
