import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/format/bn_format.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/download_utils.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/domain/election_admin_entities.dart';
import '../../governance/domain/governance_entities.dart';
import '../../governance/pages/governance_labels.dart';
import '../../governance/pages/governance_widgets.dart' show GovBadge, govDate;
import '../../member/presentation/widgets/member_ui.dart' show Gutter;
import '../data/elections_admin_repository.dart';
import '../presentation/bloc/elections_admin_cubits.dart';
import '../presentation/widgets/election_admin_detail_view.dart';
import '../presentation/widgets/election_create_card.dart';
import '../presentation/widgets/management_page_kit.dart' show CardGrid;
import '../presentation/widgets/row_decision_view.dart';

/// `/elections-admin` (Angular ElectionsAdminComponent): all elections, a form
/// for a new one, and one election with its steps in place of the list.
class ElectionsAdminPage extends StatefulWidget {
  const ElectionsAdminPage({super.key, this.repository, this.openFile = saveAndOpenFile});

  final ElectionsAdminRepository? repository;
  final FileOpener openFile;

  @override
  State<ElectionsAdminPage> createState() => _ElectionsAdminPageState();
}

class _ElectionsAdminPageState extends State<ElectionsAdminPage> {
  late final _repository = widget.repository ?? ElectionsAdminRepository(apiClient: sl<ApiClient>());
  late final _list = ElectionsListCubit(_repository)..load();
  int? _openId;
  bool _isCreating = false;

  @override
  void dispose() {
    _list.close();
    super.dispose();
  }

  /// The status may have changed while the election was open.
  void _back() {
    setState(() => _openId = null);
    _list.load();
  }

  Future<bool> _create(ElectionDraft draft) async {
    final created = await _list.create(draft);
    if (created == null) return false;
    if (!mounted) return true;
    showAppToast(context, AppLocalizations.of(context).electionsAdminCreated);
    setState(() {
      _isCreating = false;
      _openId = created.id;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final openId = _openId;
    if (openId != null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _back();
        },
        child: BlocProvider(
          key: ValueKey(openId),
          create: (_) => ElectionDetailCubit(_repository, openId)..load(),
          child: ElectionAdminDetailView(onBack: _back, openFile: widget.openFile),
        ),
      );
    }
    final l = AppLocalizations.of(context);
    return BlocProvider.value(
      value: _list,
      child: RowDecisionView<ElectionsListCubit, List<Election>>(
        header: [
          PageHeader(title: l.electionsAdminTitle, subtitle: l.electionsAdminSubtitle, icon: Icons.how_to_reg_outlined),
          _createSection(l),
        ],
        builder: _content,
      ),
    );
  }

  Widget _createSection(AppLocalizations l) {
    if (_isCreating) {
      return ElectionCreateCard(onCreate: _create, onClose: () => setState(() => _isCreating = false));
    }
    return Gutter(
      vertical: 6,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppButton(
          key: const Key('electionNew'),
          label: l.electionsAdminCreateTitle,
          icon: Icons.add,
          onPressed: () => setState(() => _isCreating = true),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, ElectionsListCubit cubit, List<Election> elections) {
    final l = AppLocalizations.of(context);
    if (elections.isEmpty) return [EmptyState(message: l.electionsAdminEmpty, icon: Icons.how_to_vote_outlined)];
    final theme = Theme.of(context);
    return [
      Gutter(
        vertical: 6,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.electionsAdminListTitle, style: theme.textTheme.titleMedium),
          Text(l.electionsAdminListSub(bnNumber(elections.length, locale: l.localeName)),
              style: theme.textTheme.bodySmall),
        ]),
      ),
      CardGrid(maxColumns: 2, children: [for (final e in elections) _card(context, l, e)]),
    ];
  }

  Widget _card(BuildContext context, AppLocalizations l, Election e) => AppCard(
        key: Key('election_${e.id}'),
        margin: EdgeInsets.zero,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(e.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          GovBadge(electionTone(e.status), electionStatusLabel(l, e.status)),
          const SizedBox(height: 6),
          Text(l.govElectionsNominationWindow(govDate(context, e.nominationStart), govDate(context, e.nominationEnd))),
          Text(l.govElectionsVotingWindow(govDate(context, e.votingStart), govDate(context, e.votingEnd))),
          const SizedBox(height: 8),
          AppButton(
            key: Key('electionManage_${e.id}'),
            label: l.electionsAdminManage,
            icon: Icons.arrow_forward,
            variant: AppButtonVariant.secondary,
            onPressed: () => setState(() => _openId = e.id),
          ),
        ]),
      );
}
