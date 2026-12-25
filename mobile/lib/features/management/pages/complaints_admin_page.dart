import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/format/bn_format.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/download_utils.dart';
import '../../../shared/widgets/widgets.dart';
import '../../member/presentation/widgets/member_ui.dart' show Gutter, NoticeBanner, NoticeTone;
import '../../registers/pages/register_widgets.dart' show sessionPermissions;
import '../data/complaints_admin_repository.dart';
import '../presentation/bloc/complaints_admin_cubit.dart';
import '../presentation/widgets/complaint_admin_card.dart';
import '../presentation/widgets/management_page_kit.dart' show CardGrid;
import '../presentation/widgets/row_decision_view.dart';

/// Filter chips in the order of the web; null shows everything.
const _filters = <String?>['submitted', 'acknowledged', 'investigating', 'resolved', 'closed', null];

/// `/complaints-admin` (Angular ComplaintsAdminComponent): every member
/// complaint with its deadlines, and the steps from receipt to closing.
class ComplaintsAdminPage extends StatefulWidget {
  const ComplaintsAdminPage({super.key, this.repository, this.permissions, this.openFile = saveAndOpenFile});

  final ComplaintsAdminRepository? repository;

  /// The session's permissions by default.
  final Set<String>? permissions;
  final FileOpener openFile;

  @override
  State<ComplaintsAdminPage> createState() => _ComplaintsAdminPageState();
}

class _ComplaintsAdminPageState extends State<ComplaintsAdminPage> {
  late final _permissions = widget.permissions ?? sessionPermissions();
  String? _filter;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => ComplaintsAdminCubit(
        widget.repository ?? ComplaintsAdminRepository(apiClient: sl<ApiClient>()),
      )..load(),
      child: RowDecisionView<ComplaintsAdminCubit, ComplaintsAdminData>(
        header: [
          PageHeader(title: l.complaintsAdminTitle, subtitle: l.complaintsAdminSubtitle, icon: Icons.inbox_outlined),
        ],
        builder: _content,
      ),
    );
  }

  List<Widget> _content(BuildContext context, ComplaintsAdminCubit cubit, ComplaintsAdminData data) {
    final l = AppLocalizations.of(context);
    final shown = [
      for (final c in data.complaints)
        if (_filter == null || c.status == _filter) c,
    ];
    return [
      if (data.overdueCount > 0)
        NoticeBanner(
          tone: NoticeTone.error,
          message: l.complaintsAdminOverdueNotice(bnNumber(data.overdueCount, locale: l.localeName)),
        ),
      _filterBar(l, data),
      if (shown.isEmpty)
        EmptyState(message: l.complaintsAdminEmpty, icon: Icons.inbox_outlined)
      else
        CardGrid(maxColumns: 2, children: [
          for (final c in shown)
            ComplaintAdminCard(
              key: ValueKey('complaintCard_${c.id}'),
              complaint: c,
              categoryName: data.categoryName(c.category),
              cubit: cubit,
              canManage: _permissions.contains('complaint.manage'),
              canInvestigate: _permissions.contains('complaint.investigate'),
              openFile: widget.openFile,
            ),
        ]),
    ];
  }

  Widget _filterBar(AppLocalizations l, ComplaintsAdminData data) {
    String label(String? status) {
      final count = status == null ? data.complaints.length : data.complaints.where((c) => c.status == status).length;
      final name = switch (status) {
        'submitted' => l.complaintsAdminFiltersSubmitted,
        'acknowledged' => l.complaintsAdminFiltersAcknowledged,
        'investigating' => l.complaintsAdminFiltersInvestigating,
        'resolved' => l.complaintsAdminFiltersResolved,
        'closed' => l.complaintsAdminFiltersClosed,
        _ => l.complaintsAdminFiltersAll,
      };
      return '$name (${bnNumber(count, locale: l.localeName)})';
    }

    return Gutter(
      vertical: 6,
      child: Wrap(spacing: 8, runSpacing: 4, children: [
        for (final status in _filters)
          ChoiceChip(
            key: Key('complaintFilter_${status ?? 'all'}'),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            label: Text(label(status)),
            selected: _filter == status,
            onSelected: (_) => setState(() => _filter = status),
          ),
      ]),
    );
  }
}
