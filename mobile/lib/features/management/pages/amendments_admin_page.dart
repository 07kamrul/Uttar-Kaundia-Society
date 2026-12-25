import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/format/bn_format.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_error_messages.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/download_utils.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/pages/amendment_widgets.dart' show AmendmentProposeForm;
import '../../governance/pages/governance_labels.dart' show amendStatusLabel;
import '../../governance/presentation/list_form_cubit.dart';
import '../../member/presentation/widgets/member_ui.dart' show Gutter, NoticeBanner, NoticeTone;
import '../data/amendments_admin_repository.dart';
import '../presentation/bloc/amendments_admin_cubit.dart';
import '../presentation/widgets/amendment_admin_card.dart';
import '../presentation/widgets/constitution_versions_section.dart';
import '../presentation/widgets/management_page_kit.dart' show CardGrid;
import '../presentation/widgets/membership_governance_widgets.dart' show GovernanceError;
import '../presentation/widgets/row_decision_view.dart';

/// Filter chips in the order of the web; null shows everything.
const _filters = <String?>[null, 'submitted', 'scheduled', 'adopted', 'rejected', 'withdrawn'];

/// `/amendments-admin` (Angular management AmendmentsComponent): proposals on
/// their way through a meeting, and the versions of the constitution.
class AmendmentsAdminPage extends StatefulWidget {
  const AmendmentsAdminPage({super.key, this.repository, this.openFile = saveAndOpenFile});

  final AmendmentsAdminRepository? repository;
  final FileOpener openFile;

  @override
  State<AmendmentsAdminPage> createState() => _AmendmentsAdminPageState();
}

class _AmendmentsAdminPageState extends State<AmendmentsAdminPage> {
  String? _filter;
  bool _isCreating = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => AmendmentsAdminCubit(
        widget.repository ?? AmendmentsAdminRepository(apiClient: sl<ApiClient>()),
      )..load(),
      child: RowDecisionView<AmendmentsAdminCubit, AmendmentsAdminData>(
        header: [
          PageHeader(title: l.amendmentsAdminTitle, subtitle: l.amendmentsAdminSubtitle, icon: Icons.gavel_outlined),
          NoticeBanner(tone: NoticeTone.warning, message: l.amendmentsDissolutionNotice),
          if (_isCreating) _createForm(l) else _createButton(l),
        ],
        builder: _content,
      ),
    );
  }

  Widget _createButton(AppLocalizations l) => Gutter(
        vertical: 6,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            key: const Key('amendmentNew'),
            label: l.amendmentsAdminCreate,
            icon: Icons.add,
            onPressed: () => setState(() => _isCreating = true),
          ),
        ),
      );

  Widget _createForm(AppLocalizations l) =>
      BlocBuilder<AmendmentsAdminCubit, ListFormState<AmendmentsAdminData>>(builder: (context, state) {
        final cubit = context.read<AmendmentsAdminCubit>();
        final error = cubit.errorOf(AmendmentsAdminCubit.createRow);
        return AmendmentProposeForm(
          title: l.amendmentsAdminCreate,
          isBusy: cubit.isLocked,
          error: error == null ? null : GovernanceError(apiErrorMessage(l, error)),
          onClose: () => setState(() => _isCreating = false),
          onSubmit: ({required title, required rationale, required proposedText, required isDissolution}) async {
            final ok = await cubit.create(
                title: title, rationale: rationale, proposedText: proposedText, isDissolution: isDissolution);
            if (ok && context.mounted) {
              showAppToast(context, l.amendmentsSubmitSuccess);
              setState(() => _isCreating = false);
            }
            return ok;
          },
        );
      });

  List<Widget> _content(BuildContext context, AmendmentsAdminCubit cubit, AmendmentsAdminData data) {
    final l = AppLocalizations.of(context);
    final shown = [
      for (final p in data.proposals)
        if (_filter == null || p.status == _filter) p,
    ];
    return [
      _filterBar(l, data),
      if (shown.isEmpty)
        EmptyState(message: l.amendmentsNoProposals, icon: Icons.gavel_outlined)
      else
        CardGrid(maxColumns: 2, children: [
          for (final p in shown)
            AmendmentAdminCard(
              key: ValueKey('amendmentCard_${p.id}'),
              proposal: p,
              meetings: data.meetings,
              cubit: cubit,
              openFile: widget.openFile,
            ),
        ]),
      ConstitutionVersionsSection(versions: data.versions, cubit: cubit),
    ];
  }

  Widget _filterBar(AppLocalizations l, AmendmentsAdminData data) {
    String label(String? status) {
      final count = status == null ? data.proposals.length : data.proposals.where((p) => p.status == status).length;
      final name = status == null ? l.amendmentsStatusesAll : amendStatusLabel(l, status);
      return '$name (${bnNumber(count, locale: l.localeName)})';
    }

    return Gutter(
      vertical: 6,
      child: Wrap(spacing: 8, runSpacing: 4, children: [
        for (final status in _filters)
          ChoiceChip(
            key: Key('amendmentFilter_${status ?? 'all'}'),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            label: Text(label(status)),
            selected: _filter == status,
            onSelected: (_) => setState(() => _filter = status),
          ),
      ]),
    );
  }
}
