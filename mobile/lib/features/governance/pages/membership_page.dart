import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/document_picker.dart';
import '../../../shared/widgets/widgets.dart';
import '../../member/presentation/widgets/member_ui.dart';
import '../data/membership_repository.dart';
import '../domain/membership_entities.dart';
import '../presentation/membership_cubit.dart';
import 'governance_widgets.dart';
import 'membership_appeals_tab.dart';
import 'membership_applications_tab.dart';
import 'membership_notices_tab.dart';
import 'membership_waivers_tab.dart';

enum _Tab { applications, appeals, waivers, notices }

/// `/membership`: the member's applications, appeals, fee waivers and
/// suspension/termination notices (Angular MembershipComponent).
class MembershipPage extends StatefulWidget {
  const MembershipPage({super.key, this.repository, this.pickFile = pickDocument});

  final MembershipRepository? repository;
  final DocumentPicker pickFile;

  @override
  State<MembershipPage> createState() => _MembershipPageState();
}

class _MembershipPageState extends State<MembershipPage> {
  _Tab _tab = _Tab.applications;
  AppealTarget? _appealTarget;

  void _open(_Tab tab) => setState(() {
        _tab = tab;
        _appealTarget = null;
      });

  void _appeal(AppealTarget target) => setState(() {
        _tab = _Tab.appeals;
        _appealTarget = target;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) =>
          MembershipCubit(widget.repository ?? MembershipRepository(apiClient: sl<ApiClient>()))..load(),
      child: GovPage<MembershipCubit, MembershipData>(
        title: l10n.membershipGovTitle,
        subtitle: l10n.membershipGovSubtitle,
        icon: Icons.badge_outlined,
        builder: (context, data, state) => [
          _TabBar(selected: _tab, onSelected: _open),
          ...switch (_tab) {
            _Tab.applications => [
                MembershipApplyForm(state: state, pickFile: widget.pickFile),
                MembershipApplicationList(applications: data.applications, onAppeal: _appeal),
              ],
            _Tab.appeals => [
                MembershipAppealForm(state: state, data: data, initialTarget: _appealTarget),
                MembershipAppealList(appeals: data.appeals),
              ],
            _Tab.waivers => [
                MembershipWaiverForm(state: state),
                MembershipWaiverList(waivers: data.waivers),
              ],
            _Tab.notices => [MembershipNoticeList(actions: data.actions, state: state)],
          },
        ],
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.selected, required this.onSelected});

  final _Tab selected;
  final ValueChanged<_Tab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String label(_Tab t) => switch (t) {
          _Tab.applications => l10n.membershipGovTabsApplications,
          _Tab.appeals => l10n.membershipGovTabsAppeals,
          _Tab.waivers => l10n.membershipGovTabsWaivers,
          _Tab.notices => l10n.membershipGovTabsNotices,
        };
    return Gutter(
      vertical: 6,
      child: Wrap(spacing: 8, runSpacing: 4, children: [
        for (final t in _Tab.values)
          ChoiceChip(
            key: Key('membershipTab_${t.name}'),
            label: Text(label(t)),
            selected: t == selected,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            onSelected: (_) => onSelected(t),
          ),
      ]),
    );
  }
}

/// A list that could not be loaded offers a retry instead of looking empty.
class MembershipListError extends StatelessWidget {
  const MembershipListError({super.key});

  @override
  Widget build(BuildContext context) => InlineError(
        message: AppLocalizations.of(context).commonLoadFailed,
        onRetry: context.read<MembershipCubit>().load,
      );
}
