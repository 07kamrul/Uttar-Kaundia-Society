import 'package:flutter/material.dart';

import '../../../../core/navigation/nav_items.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';

/// Profile > "আমার সদস্যপদ" and "নিরাপত্তা" (Angular ProfileDisplayComponent):
/// links to the profile area's own pages, and log out.
class ProfileLinksCard extends StatelessWidget {
  const ProfileLinksCard({
    super.key,
    required this.can,
    required this.isMember,
    required this.onOpen,
    required this.onLogout,
  });

  final bool Function(String) can;
  final bool isMember;
  final ValueChanged<String> onOpen;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final links = AppNav.profileItems(can: can, isMember: isMember);
    final membership = links.where((i) => i.route == AppNav.membershipRoute);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (membership.isNotEmpty)
        AppCard(
          title: l10n.profileAccountTitle,
          child: Column(children: [for (final i in membership) _LinkRow(item: i, onOpen: onOpen)]),
        ),
      AppCard(
        title: l10n.profileSecurityTitle,
        child: Column(children: [
          for (final i in links.where((i) => i.route != AppNav.membershipRoute)) _LinkRow(item: i, onOpen: onOpen),
          ListTile(
            key: const Key('profileLogout'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.logout),
            title: Text(l10n.navLogout),
            onTap: onLogout,
          ),
        ]),
      ),
    ]);
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.item, required this.onOpen});

  final NavItem item;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(item.icon),
        title: Text(item.labelKey(AppLocalizations.of(context))),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => onOpen(item.route),
      );
}
