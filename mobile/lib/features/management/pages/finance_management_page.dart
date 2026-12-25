import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/layout/responsive.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/pages/governance_widgets.dart';
import '../../registers/pages/register_widgets.dart' show sessionPermissions;
import '../data/admin_repository.dart';
import '../domain/finance_entities.dart';
import '../presentation/bloc/finance_bloc.dart';
import '../presentation/widgets/finance_decisions.dart';
import '../presentation/widgets/finance_filter_panel.dart';
import '../presentation/widgets/finance_notice_dialog.dart';
import '../presentation/widgets/finance_overview.dart';
import '../presentation/widgets/finance_txn_card.dart';
import '../presentation/widgets/management_page_kit.dart';
import '../presentation/widgets/management_widgets.dart';
import 'finance_transaction_form.dart';

const _secondApprovalPermission = 'fund.approve_secondary';
const _allMembersPermission = 'member.view_all';
const _settingsPermission = 'manage_system_config';

/// Finance management (Angular finance-management): summary, filters, ledger
/// and the steps from draft to approval, including the second approval of
/// large expenses.
class FinanceManagementPage extends StatelessWidget {
  const FinanceManagementPage({
    super.key,
    this.adminRepository,
    this.financeRepository,
    this.permissions,
    this.pickReceipt,
    this.now = DateTime.now,
  });

  /// Test seams; the live services by default.
  final AdminRepository? adminRepository;
  final FinanceRepository? financeRepository;
  final Set<String>? permissions;
  final ReceiptPicker? pickReceipt;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final granted = permissions ?? sessionPermissions();
    return BlocProvider(
      create: (_) => FinanceBloc(
        adminRepository: adminRepository ?? AdminRepository(apiClient: sl<ApiClient>()),
        financeRepository: financeRepository ?? FinanceRepository(apiClient: sl<ApiClient>()),
        canSeeDues: granted.contains(_allMembersPermission),
      )..add(const FinanceInitRequested()),
      child: BlocBuilder<FinanceBloc, FinanceState>(
        builder: (context, state) => _Ledger(
          bloc: context.read<FinanceBloc>(),
          state: state,
          granted: granted,
          pickReceipt: pickReceipt,
          now: now(),
        ),
      ),
    );
  }
}

class _Ledger extends StatelessWidget {
  const _Ledger({
    required this.bloc,
    required this.state,
    required this.granted,
    required this.pickReceipt,
    required this.now,
  });

  final FinanceBloc bloc;
  final FinanceState state;
  final Set<String> granted;
  final ReceiptPicker? pickReceipt;
  final DateTime now;

  void _openForm(BuildContext context, [FinanceTransaction? editing]) => showFinanceTransactionForm(
        context,
        bloc: bloc,
        editing: editing,
        canAddCategory: granted.contains(_settingsPermission),
        pickReceipt: pickReceipt,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      floatingActionButton: AddFab(
        label: l10n.adminFinanceManagementCreate,
        onPressed: state.busy ? null : () => _openForm(context),
      ),
      body: PageBody(
        padding: const EdgeInsets.only(bottom: kFabClearance),
        onRefresh: () => reloadAndWait<FinanceEvent, FinanceState>(
          bloc,
          const FinanceInitRequested(),
          whileLoading: (s) => s.loading,
        ),
        children: [
          PageHeader(
            icon: Icons.account_balance_outlined,
            title: l10n.adminFinanceManagementTitle,
            subtitle: l10n.adminFinanceManagementSubtitle,
            actions: [_noticeButton(context, l10n)],
          ),
          FinanceOverviewSection(
            overview: state.overview,
            failed: state.overviewFailed,
            topDues: state.topDues,
            onRetry: () => bloc.add(const FinanceOverviewLoadRequested()),
            onViewPending: () => bloc.add(const FinanceFiltersChanged(statusFilter: FinanceStatus.pending)),
          ),
          FinanceFilterPanel(bloc: bloc, state: state),
          ..._rows(context, l10n),
        ],
      ),
    );
  }

  Widget _noticeButton(BuildContext context, AppLocalizations l10n) {
    final label =
        state.noticeDone ? l10n.adminFinanceManagementNoticeDone : l10n.adminFinanceManagementNoticePublish;
    final icon = state.noticeDone ? Icons.check_circle_outline : Icons.campaign_outlined;
    final onPressed = state.busy ? null : () => showFinanceNoticeDialog(context, bloc);
    const key = Key('financeNotice');
    if (context.isCompact) {
      return IconButton.filledTonal(key: key, tooltip: label, icon: Icon(icon), onPressed: onPressed);
    }
    return AppButton(
        key: key, label: label, icon: icon, variant: AppButtonVariant.secondary, onPressed: onPressed);
  }

  List<Widget> _rows(BuildContext context, AppLocalizations l10n) {
    final ledger = state.ledger;
    if (state.loading && ledger == null) return const [SkeletonLoader(lines: 6)];
    if (state.error != null) {
      return [
        InlineError(
          message: l10n.adminFinanceManagementErrorsLoadFailed,
          onRetry: () => bloc.add(const FinanceRefreshRequested()),
        ),
      ];
    }
    if (ledger == null || ledger.items.isEmpty) {
      return [
        EmptyState(
          icon: Icons.receipt_long_outlined,
          message: '${l10n.adminFinanceManagementLedgerEmpty}\n${l10n.adminFinanceManagementLedgerEmptyHint}',
        ),
      ];
    }
    return [
      SectionTitle(l10n.adminFinanceManagementLedgerCount(govNumber(context, ledger.total))),
      ReloadingBar(visible: state.loading),
      ManagementRecordGrid(children: [for (final txn in ledger.items) _row(context, txn)]),
      _pager(context, l10n),
    ];
  }

  Widget _pager(BuildContext context, AppLocalizations l10n) => PageStepper(
        label: l10n.adminFinanceManagementLedgerPage(
            govNumber(context, state.page), govNumber(context, bloc.totalPages)),
        onPrevious: state.page > 1 ? () => bloc.add(const FinancePageChanged(delta: -1)) : null,
        onNext: state.page < bloc.totalPages ? () => bloc.add(const FinancePageChanged(delta: 1)) : null,
      );

  Widget _row(BuildContext context, FinanceTransaction txn) => FinanceTxnCard(
        key: ValueKey(txn.id),
        txn: txn,
        isExpanded: state.expandedId == txn.id,
        incomeSources: state.incomeSources,
        onToggle: () => bloc.add(FinanceRowToggled(id: txn.id)),
        actions: FinanceTxnActions(
          txn: txn,
          bloc: bloc,
          isBusy: state.busy,
          canSecondApprove: granted.contains(_secondApprovalPermission),
          onEdit: () => _openForm(context, txn),
          now: now,
        ),
      );
}
