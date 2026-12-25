import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/layout/responsive.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/permission_groups.dart';
import '../../domain/rbac_entities.dart';
import '../bloc/rbac_bloc.dart';
import 'roles_users_tab.dart';

/// Tab 1 of the roles page: choose a role, search and switch its permissions.
/// Changes of every role are collected and saved together after a yes.
class RolesMatrixTab extends StatefulWidget {
  const RolesMatrixTab({super.key});

  @override
  State<RolesMatrixTab> createState() => _RolesMatrixTabState();
}

class _RolesMatrixTabState extends State<RolesMatrixTab> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _selectRole(RoleDef role) {
    setState(_search.clear);
    context.read<RbacBloc>().add(RbacRoleSelected(role.id));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocConsumer<RbacBloc, RbacState>(
      listenWhen: (a, b) => a.savingMatrix && !b.savingMatrix && !b.matrixSaveError,
      listener: (context, _) => showAppToast(context, loc.adminRoleManagementSaved),
      builder: (context, state) {
        final role = state.selectedRole;
        if (role == null) {
          return EmptyState(icon: Icons.shield_outlined, message: loc.superadminRolesEmpty);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: PageBody(
                onRefresh: () => refreshRbac(context.read<RbacBloc>()),
                children: [
                  SectionTitle(loc.adminRoleManagementRoleListLabel),
                  _RoleChips(state: state, onSelected: _selectRole),
                  if (state.matrixSaveError)
                    InlineError(message: loc.adminRoleManagementErrorsSaveChangeFailed),
                  ..._permissions(context, state, role),
                ],
              ),
            ),
            if (state.changes.isNotEmpty) _SaveBar(state: state),
          ],
        );
      },
    );
  }

  List<Widget> _permissions(BuildContext context, RbacState state, RoleDef role) {
    final loc = AppLocalizations.of(context);
    final isSearching = _search.text.trim().isNotEmpty;
    final groups = groupPermissions(state.permissions, _search.text);
    final enabled = role.isSuperAdmin ? state.permissions.length : state.draftKeys.length;
    String number(int n) => bnNumber(n, locale: loc.localeName);
    return [
      Padding(
        padding: EdgeInsets.fromLTRB(context.pageGutter, 12, context.pageGutter, 4),
        child: Text(
          loc.adminRoleManagementEnabledCount(number(state.permissions.length), number(enabled)),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
      if (role.isSuperAdmin)
        const _LockedBanner()
      else
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.pageGutter, vertical: 4),
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              labelText: loc.adminRoleManagementSearchPlaceholder,
            ),
          ),
        ),
      if (groups.isEmpty)
        EmptyState(icon: Icons.search_off, message: loc.adminRoleManagementNoSearchResults)
      else
        Padding(
          padding: EdgeInsets.fromLTRB(context.pageGutter, 8, context.pageGutter, 0),
          child: ResponsiveGrid(
            minItemWidth: 300,
            maxColumns: 2,
            children: [
              for (final group in groups)
                _GroupTile(
                  // A search opens what it found; closing it folds the groups again.
                  key: ValueKey('${role.id}-${group.category.name}-$isSearching'),
                  group: group,
                  state: state,
                  isLocked: role.isSuperAdmin,
                  isOpen: isSearching || !context.isCompact,
                ),
            ],
          ),
        ),
    ];
  }
}

String _categoryLabel(AppLocalizations loc, PermissionCategory category) => switch (category) {
      PermissionCategory.access => loc.adminRoleManagementCategoriesAccess,
      PermissionCategory.members => loc.adminRoleManagementCategoriesMembers,
      PermissionCategory.properties => loc.adminRoleManagementCategoriesProperties,
      PermissionCategory.feesFinance => loc.adminRoleManagementCategoriesFeesFinance,
      PermissionCategory.complaints => loc.adminRoleManagementCategoriesComplaints,
      PermissionCategory.content => loc.adminRoleManagementCategoriesContent,
      PermissionCategory.reports => loc.adminRoleManagementCategoriesReports,
      PermissionCategory.selfService => loc.adminRoleManagementCategoriesSelfService,
      PermissionCategory.other => loc.adminRoleManagementCategoriesOther,
    };

class _RoleChips extends StatelessWidget {
  const _RoleChips({required this.state, required this.onSelected});

  final RbacState state;
  final ValueChanged<RoleDef> onSelected;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    String label(RoleDef role) {
      final people = state.peopleWith(role);
      return [
        roleNameLabel(loc, role.name),
        if (people != null) loc.adminRoleManagementRoleListMemberCount(bnNumber(people, locale: loc.localeName)),
      ].join(' · ');
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.pageGutter),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final role in state.roles)
            ChoiceChip(
              avatar: Icon(
                role.isSuperAdmin ? Icons.lock_outline : Icons.badge_outlined,
                size: 18,
                semanticLabel: role.isSuperAdmin ? loc.adminRoleManagementRoleListLocked : null,
              ),
              showCheckmark: false,
              label: Text(label(role)),
              tooltip: role.description,
              selected: state.selectedRoleId == role.id,
              onSelected: (_) => onSelected(role),
            ),
        ],
      ),
    );
  }
}

class _LockedBanner extends StatelessWidget {
  const _LockedBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.symmetric(horizontal: context.pageGutter, vertical: 4),
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Icon(Icons.verified_user_outlined, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).adminRoleManagementSuperAdminNote,
              style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w600),
            ),
          ),
        ]),
      ),
    );
  }
}

/// One heading with its permissions; the switch turns all of them on or off.
class _GroupTile extends StatelessWidget {
  const _GroupTile({
    super.key,
    required this.group,
    required this.state,
    required this.isLocked,
    required this.isOpen,
  });

  final PermissionGroup group;
  final RbacState state;
  final bool isLocked;
  final bool isOpen;

  bool _isOn(PermissionDef permission) => isLocked || state.draftKeys.contains(permission.key);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final bloc = context.read<RbacBloc>();
    final granted = group.permissions.where(_isOn).length;
    final isAllOn = granted == group.permissions.length;
    final canEdit = !isLocked && !state.savingMatrix;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: isOpen,
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(_categoryLabel(loc, group.category)),
        subtitle: Text(
          bnNumber('$granted / ${group.permissions.length}', locale: loc.localeName),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        children: [
          if (!isLocked)
            SwitchListTile(
              key: Key('groupAll_${group.category.name}'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: Text(loc.adminRoleManagementGroupAllOn),
              value: isAllOn,
              onChanged: canEdit
                  ? (value) => bloc.add(
                      RbacPermissionsSet([for (final p in group.permissions) p.key], isEnabled: value))
                  : null,
            ),
          for (final permission in group.permissions)
            AppCheckbox(
              label: permission.description,
              value: _isOn(permission),
              onChanged: canEdit ? (_) => bloc.add(RbacPermissionToggled(permission.key)) : null,
            ),
        ],
      ),
    );
  }
}

/// How many changes wait, and what to do with them.
class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.state});

  final RbacState state;

  Future<void> _save(BuildContext context) async {
    final bloc = context.read<RbacBloc>();
    final isSure = await showDialog<bool>(context: context, builder: (_) => _ConfirmChanges(state: state));
    if (isSure ?? false) bloc.add(const RbacMatrixSaveRequested());
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Material(
      elevation: 3,
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: ResponsiveCenter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.pageGutter, vertical: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
              Text(
                loc.adminRoleManagementUnsavedCount(bnNumber(state.changes.length, locale: loc.localeName)),
                style: theme.textTheme.bodyMedium,
              ),
              Row(spacing: 12, children: [
                Expanded(
                  child: AppButton(
                    label: loc.adminRoleManagementUnsavedCancel,
                    variant: AppButtonVariant.secondary,
                    onPressed: state.savingMatrix
                        ? null
                        : () => context.read<RbacBloc>().add(const RbacDraftsDiscarded()),
                  ),
                ),
                Expanded(
                  child: AppButton(
                    label: loc.adminRoleManagementUnsavedSave,
                    icon: Icons.save_outlined,
                    loading: state.savingMatrix,
                    onPressed: () => _save(context),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Names every change before it takes effect.
class _ConfirmChanges extends StatelessWidget {
  const _ConfirmChanges({required this.state});

  final RbacState state;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String permission(String key) =>
        state.permissions.where((p) => p.key == key).firstOrNull?.description ?? key;
    return AlertDialog(
      scrollable: true,
      title: Text(loc.adminRoleManagementConfirmTitle),
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
        Text(loc.adminRoleManagementConfirmMessage),
        for (final change in state.changes)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(
              change.isEnabled ? Icons.add_circle_outline : Icons.remove_circle_outline,
              size: 20,
              color: change.isEnabled ? theme.colorScheme.primary : theme.colorScheme.error,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${roleNameLabel(loc, change.role.name)}: ${permission(change.permissionKey)} — '
                '${change.isEnabled ? loc.adminRoleManagementConfirmEnabled : loc.adminRoleManagementConfirmDisabled}',
              ),
            ),
          ]),
      ]),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(loc.adminRoleManagementUnsavedCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(loc.adminRoleManagementUnsavedSave),
        ),
      ],
    );
  }
}
