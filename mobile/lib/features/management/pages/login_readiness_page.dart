import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injector.dart';
import '../../../core/enums/enums.dart';
import '../../../core/format/bn_format.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/presentation/list_form_cubit.dart';
import '../data/console_repository.dart';
import '../domain/login_readiness.dart';
import '../presentation/bloc/login_readiness_cubit.dart';
import 'submissions_list_page.dart' show statusLabel;

/// Read-only report to check before login by phone is switched on
/// (manage_system_config; Angular login-readiness).
class LoginReadinessPage extends StatelessWidget {
  const LoginReadinessPage({super.key, this.repository});

  /// Test seam; the live repository by default.
  final LoginReadinessRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) =>
            LoginReadinessCubit(repository: repository ?? LoginReadinessRepository(apiClient: sl<ApiClient>()))
              ..load(),
        child: const _View(),
      );
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocBuilder<LoginReadinessCubit, ListFormState<LoginReadiness>>(
      builder: (context, state) {
        final cubit = context.read<LoginReadinessCubit>();
        final report = state.data;
        return PageBody(
          onRefresh: cubit.load,
          children: [
            PageHeader(
              icon: Icons.phonelink_lock_outlined,
              title: l.loginReadinessTitle,
              subtitle: l.loginReadinessSubtitle,
            ),
            if (state.loadError != null)
              InlineError(message: l.loginReadinessLoadError, onRetry: cubit.load)
            else if (report == null)
              const SkeletonLoader(lines: 4, height: 80)
            else
              ..._report(context, l, report, onRefresh: state.loading ? null : cubit.load),
          ],
        );
      },
    );
  }

  List<Widget> _report(BuildContext context, AppLocalizations l, LoginReadiness r, {VoidCallback? onRefresh}) {
    String n(int v) => bnNumber(v, locale: l.localeName);
    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(r.phoneLoginEnabled ? l.loginReadinessOn : l.loginReadinessOff),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(l.loginReadinessWithLogin)),
                Text(n(r.membersWithLogin), style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            if (r.openPhoneFixes > 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('readinessOpenFixes'),
                  onPressed: () => context.go('/phone-fixes'),
                  child: Text('${l.loginReadinessOpenFixes}: ${n(r.openPhoneFixes)}'),
                ),
              ),
            if (r.isClear) ...[const SizedBox(height: 8), Text(l.loginReadinessClear)],
            const SizedBox(height: 12),
            AppButton(label: l.loginReadinessRefresh, icon: Icons.refresh, onPressed: onRefresh),
          ],
        ),
      ),
      if (r.mobileGroups.isNotEmpty) ...[
        SectionTitle('${l.loginReadinessSharedMobiles} (${n(r.mobileGroupCount)})'),
        for (final g in r.mobileGroups) _GroupCard(group: g),
      ],
      if (r.emailGroups.isNotEmpty) ...[
        SectionTitle(l.loginReadinessSharedEmails),
        for (final g in r.emailGroups) _GroupCard(group: g),
      ],
      if (r.unreadableMobiles.isNotEmpty)
        AppCard(
          title: l.loginReadinessUnreadable,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final u in r.unreadableMobiles) _Line([u.memberCode, u.raw]),
            ],
          ),
        ),
    ];
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group});

  final SharedContactGroup group;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppCard(
      title: group.contact,
      trailing: group.isBlocking ? StatusBadge(label: l.loginReadinessBlocking, kind: StatusKind.rejected) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final m in group.members)
            _Line([m.memberCode, m.fullName, _status(l, m.status), if (m.hasLogin) l.loginReadinessHasLogin]),
        ],
      ),
    );
  }

  static String? _status(AppLocalizations l, String raw) {
    final status = SubmissionStatusX.fromName(raw);
    return status == SubmissionStatus.unknown ? null : statusLabel(l, status);
  }
}

/// One member per line; missing parts are left out.
class _Line extends StatelessWidget {
  const _Line(this.parts);

  final List<String?> parts;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text(parts.whereType<String>().where((p) => p.isNotEmpty).join(' · ')),
      );
}
