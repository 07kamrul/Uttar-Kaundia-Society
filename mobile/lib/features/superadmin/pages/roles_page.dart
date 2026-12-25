import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/layout/responsive.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/rbac_repository.dart';
import '../presentation/bloc/rbac_bloc.dart';
import '../presentation/widgets/roles_matrix_tab.dart';
import '../presentation/widgets/roles_users_tab.dart';

/// Port of the Angular RoleManagementComponent: permission matrix per role,
/// create-administrator form and per-user permission overrides. The wide
/// matrix becomes role chips + permission groups (expansion tiles on phones,
/// a two-column card grid on tablets); the two halves of the Angular page
/// become tabs (Roles / Users).
class RolesPage extends StatelessWidget {
  final String? id;
  final String? propertyId;
  final String? returnUrl;
  const RolesPage({super.key, this.id, this.propertyId, this.returnUrl});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RbacBloc(RbacRepository(sl<ApiClient>()))..add(const RbacStarted()),
      child: const _RolesView(),
    );
  }
}

class _RolesView extends StatefulWidget {
  const _RolesView();

  @override
  State<_RolesView> createState() => _RolesViewState();
}

class _RolesViewState extends State<_RolesView> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      initialIndex: _tabIndex,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResponsiveCenter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PageHeader(
                      icon: Icons.admin_panel_settings_outlined,
                      title: loc.adminRoleManagementTitle,
                      subtitle: loc.adminRoleManagementPageSubtitle,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: context.pageGutter - 12),
                      child: AppTabs(
                        labels: [loc.superadminTabsRoles, loc.superadminTabsUsers],
                        selectedIndex: _tabIndex,
                        onChanged: (i) => setState(() => _tabIndex = i),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(child: _body(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocBuilder<RbacBloc, RbacState>(
      buildWhen: (a, b) => a.status != b.status || a.errorKind != b.errorKind,
      builder: (context, state) {
        if (isRbacLoading(state)) return const SkeletonLoader(lines: 8);
        if (state.status == RbacStatus.failure) {
          return InlineError(
            message: _loadErrorText(loc, state.errorKind),
            onRetry: () => context.read<RbacBloc>().add(const RbacStarted()),
          );
        }
        return IndexedStack(
          index: _tabIndex,
          children: const [RolesMatrixTab(), RolesUsersTab()],
        );
      },
    );
  }
}

String _loadErrorText(AppLocalizations loc, RbacErrorKind? kind) => switch (kind) {
      RbacErrorKind.loadRoles => loc.adminRoleManagementErrorsLoadRolesFailed,
      RbacErrorKind.loadUsers => loc.adminRoleManagementErrorsLoadUsersFailed,
      _ => loc.adminRoleManagementErrorsLoadPermissionsFailed,
    };
