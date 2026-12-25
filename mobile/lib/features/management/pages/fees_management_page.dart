import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/enums/enums.dart';
import '../../../core/format/bn_format.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/validation/bd_input.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/pages/governance_widgets.dart';
import '../data/fee_payments_repository.dart';
import '../data/fee_types_repository.dart';
import '../domain/fee_payment_entities.dart';
import '../presentation/bloc/fees_management_cubit.dart';
import '../presentation/fee_payment_type_texts.dart';
import '../presentation/payment_method_text.dart';
import '../presentation/widgets/date_filter_field.dart';
import '../presentation/widgets/management_page_kit.dart';
import '../presentation/widgets/management_widgets.dart';

/// Every fee payment members recorded (Angular fees-management). It took over
/// the old picnic payments page, which now links here with [initialFeeType].
class FeesManagementPage extends StatelessWidget {
  const FeesManagementPage({super.key, this.initialFeeType, this.payments, this.feeTypes});

  final String? initialFeeType;

  /// Test seams.
  final FeePaymentsRepository? payments;
  final FeeTypesRepository? feeTypes;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => FeesManagementCubit(
          payments: payments ?? FeePaymentsRepository(apiClient: sl<ApiClient>()),
          feeTypes: feeTypes ?? FeeTypesRepository(apiClient: sl<ApiClient>()),
          initialFeeType: initialFeeType ?? '',
        )..start(),
        child: BlocBuilder<FeesManagementCubit, FeesManagementState>(builder: _page),
      );

  Widget _page(BuildContext context, FeesManagementState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<FeesManagementCubit>();
    final ledger = state.ledger;
    return PageBody(
      onRefresh: cubit.reload,
      children: [
        PageHeader(
          icon: Icons.receipt_long_outlined,
          title: l10n.adminFeesManagementTitle,
          subtitle: l10n.adminFeesManagementSubtitle,
        ),
        _Filters(state: state),
        if (state.error != null)
          InlineError(message: l10n.adminFeesManagementLoadError, onRetry: cubit.reload)
        else if (ledger == null)
          const SkeletonLoader(lines: 5, height: 96)
        else
          ReloadingBar(visible: state.loading),
        if (ledger != null) ...[
          _Totals(ledger: ledger),
          if (ledger.items.isEmpty)
            EmptyState(message: l10n.adminFeesManagementEmptyState, icon: Icons.receipt_long_outlined)
          else
            CardGrid(
              children: [
                for (final p in ledger.items)
                  _PaymentCard(key: ValueKey('feePayment_${p.id}'), payment: p, state: state),
              ],
            ),
        ],
      ],
    );
  }
}

/// The filter form keeps what is typed; the ledger only follows on Apply.
class _Filters extends StatefulWidget {
  const _Filters({required this.state});

  final FeesManagementState state;

  @override
  State<_Filters> createState() => _FiltersState();
}

class _FiltersState extends State<_Filters> {
  /// Longer numbers cannot be member ids and would not fit the server's column.
  static const _maxIdDigits = 9;

  late FeePaymentsFilter _draft = widget.state.filter;
  final _member = TextEditingController();

  @override
  void dispose() {
    _member.dispose();
    super.dispose();
  }

  void _apply() {
    FocusScope.of(context).unfocus();
    context
        .read<FeesManagementCubit>()
        .apply(_draft.withMember(int.tryParse(toAsciiDigits(_member.text))));
  }

  void _reset() {
    _member.clear();
    setState(() => _draft = const FeePaymentsFilter());
    context.read<FeesManagementCubit>().apply(_draft);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loading = widget.state.loading;
    return FilterPanel(
      fields: [
        KeyedSubtree(key: const Key('feeTypeFilter'), child: _typeField(l10n)),
        TextField(
          key: const Key('feeMemberFilter'),
          controller: _member,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9০-৯]')),
            LengthLimitingTextInputFormatter(_maxIdDigits),
          ],
          decoration: InputDecoration(labelText: l10n.adminFeesManagementMemberFilter),
        ),
        DateFilterField(
          key: const Key('feeDateFrom'),
          label: '${l10n.adminFeesManagementDateRange} (${l10n.adminPicnicPaymentsDateFrom})',
          value: _draft.dateFrom,
          max: _draft.dateTo,
          onChanged: (v) => setState(() => _draft = _draft.copyWith(dateFrom: v)),
        ),
        DateFilterField(
          key: const Key('feeDateTo'),
          label: '${l10n.adminFeesManagementDateRange} (${l10n.adminPicnicPaymentsDateTo})',
          value: _draft.dateTo,
          min: _draft.dateFrom,
          onChanged: (v) => setState(() => _draft = _draft.copyWith(dateTo: v)),
        ),
      ],
      actions: [
        AppButton(
          key: const Key('feeFiltersReset'),
          label: l10n.adminFeesManagementReset,
          icon: Icons.restart_alt,
          variant: AppButtonVariant.secondary,
          onPressed: loading ? null : _reset,
        ),
        AppButton(
          key: const Key('feeFiltersApply'),
          label: l10n.adminFeesManagementApply,
          icon: Icons.filter_alt_outlined,
          loading: loading,
          onPressed: _apply,
        ),
      ],
    );
  }

  Widget _typeField(AppLocalizations l10n) => LabeledDropdown<String>(
        label: l10n.adminFeesManagementFeeTypeFilter,
        value: _draft.feeType,
        options: [
          ('', l10n.adminFeesManagementAllTypes),
          ...feePaymentTypeOptions(
            l10n,
            govLang(context),
            catalog: widget.state.catalog,
            usedKeys: {_draft.feeType, for (final p in widget.state.ledger?.items ?? const <AdminFeePayment>[]) p.feeType},
          ),
        ],
        onChanged: (v) => setState(() => _draft = _draft.copyWith(feeType: v ?? '')),
      );
}

class _Totals extends StatelessWidget {
  const _Totals({required this.ledger});

  final FeePaymentsLedger ledger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tones = AppTones.of(context);
    return ManagementStatSummary(
      key: const Key('feeTotals'),
      stats: [
        ManagementStat(
          label: l10n.adminFeesManagementTotalCollected,
          value: taka(ledger.totalCollected, locale: govLang(context)),
          icon: Icons.payments_outlined,
          accent: tones.success.color,
        ),
        ManagementStat(
          label: l10n.adminFeesManagementCount,
          value: govNumber(context, ledger.count),
          icon: Icons.receipt_long_outlined,
        ),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({super.key, required this.payment, required this.state});

  final AdminFeePayment payment;
  final FeesManagementState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = payment;
    final heads = p.additionalHeads;
    final reason = p.rejectionReason;
    return ManagementRecordCard(
      title: p.memberName ?? '#${govNumber(context, p.memberId)}',
      subtitle: feePaymentTypeLabel(l10n, govLang(context), p.feeType, state.catalog),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text(
              taka(p.amount, locale: govLang(context)),
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700),
            ),
            FitBadge(child: StatusBadge(kind: _statusKind(p.status), label: _statusText(l10n, p.status))),
          ],
        ),
        InfoRow(label: l10n.adminFeesManagementDateColumn, value: govDate(context, p.paymentDate)),
        InfoRow(label: l10n.adminFeesManagementMethodColumn, value: paymentMethodText(l10n, p.method)),
        InfoRow(label: l10n.adminFeesManagementReceiptColumn, value: p.receiptNo ?? '—'),
        if (heads != null)
          InfoRow(label: l10n.adminPicnicPaymentsHeadsColumn, value: govNumber(context, heads)),
        InfoRow(label: l10n.adminFeesManagementNoteColumn, value: p.note ?? '—'),
        if (reason != null)
          InfoRow(label: l10n.adminFinanceManagementLedgerRejectionReason, value: reason),
      ],
    );
  }

  static StatusKind _statusKind(SubmissionStatus status) => switch (status) {
        SubmissionStatus.pending => StatusKind.pending,
        SubmissionStatus.approved => StatusKind.approved,
        SubmissionStatus.rejected => StatusKind.rejected,
        SubmissionStatus.unknown => StatusKind.neutral,
      };

  static String? _statusText(AppLocalizations l10n, SubmissionStatus status) =>
      status == SubmissionStatus.unknown ? l10n.adminPaymentVerificationsMethodsOther : null;
}
