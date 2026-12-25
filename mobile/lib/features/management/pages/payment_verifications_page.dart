import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/enums/enums.dart';
import '../../../core/feature_flags/feature_flag.dart';
import '../../../core/feature_flags/feature_flag_builder.dart' show flagEnabled;
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../member/presentation/widgets/member_ui.dart';
import '../../registration/data/config_list_repository.dart';
import '../data/admin_repository.dart';
import '../data/cost_share_payment_repository.dart';
import '../data/other_fee_verification_repository.dart';
import '../data/verifications_repository.dart';
import '../domain/verification_row.dart';
import '../presentation/bloc/verification_queue_cubit.dart';
import '../presentation/widgets/management_widgets.dart';
import '../presentation/widgets/verification_bulk_bar.dart';
import '../presentation/widgets/verification_card.dart';
import '../presentation/widgets/verification_decisions.dart';
import '../presentation/widgets/verification_toolbar.dart';

/// Config-list category with the admin-editable payment reject reasons.
const kPaymentRejectReasonCategory = 'reject_reason_payment';

/// Used when the config list is empty or cannot be loaded.
const kPaymentRejectReasonFallback = [
  'TrxID মিলছে না',
  'টাকার পরিমাণ মিলছে না',
  'স্ক্রিনশট অস্পষ্ট',
  'ডুপ্লিকেট পেমেন্ট',
];

/// Committee queue for installments, cost shares and other fees reported by
/// members (Angular payment-verifications).
class PaymentVerificationsPage extends StatelessWidget {
  const PaymentVerificationsPage({
    super.key,
    this.repository,
    this.bulkEnabled,
    this.reasonSuggestions,
    this.otherFeesEnabled,
    this.otherFeeRepository,
    this.costShareRepository,
  });

  /// Test seams; the live repositories by default.
  final InstallmentPaymentRepository? repository;
  final CostSharePaymentRepository? costShareRepository;
  final OtherFeeVerificationRepository? otherFeeRepository;

  /// "Other fees" tab (pay_verify_other_fees); the flag when null.
  final bool? otherFeesEnabled;

  /// Multi-select and bulk approve (admin_bulk_verify); the flag when null.
  final bool? bulkEnabled;

  /// Canned reject reasons (admin_console). Null reads the flag: on loads the
  /// admin-editable list with the built-in fallback, off shows no chips.
  final Future<List<String>> Function()? reasonSuggestions;

  bool get _otherFeesOn => otherFeesEnabled ?? flagEnabled(FeatureFlag.payVerifyOtherFees);

  VerificationsRepository _repository() => VerificationsRepository(
        installments: repository ?? InstallmentPaymentRepository(apiClient: sl<ApiClient>()),
        costShares: costShareRepository ?? CostSharePaymentRepository(apiClient: sl<ApiClient>()),
        otherFees: _otherFeesOn
            ? otherFeeRepository ?? OtherFeeVerificationRepository(apiClient: sl<ApiClient>())
            : null,
      );

  static Future<List<String>> _configuredReasons() => ConfigListRepository(apiClient: sl<ApiClient>())
      .getValues(kPaymentRejectReasonCategory, kPaymentRejectReasonFallback);

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => VerificationQueueCubit(repository: _repository())..start(),
        child: BlocBuilder<VerificationQueueCubit, VerificationQueueState>(
          builder: (context, state) => _Queue(
            state: state,
            kinds: [
              VerificationKind.installment,
              VerificationKind.costShare,
              if (_otherFeesOn) VerificationKind.otherFee,
            ],
            bulkEnabled: bulkEnabled ?? flagEnabled(FeatureFlag.adminBulkVerify),
            decisions: VerificationDecisions(
              context.read<VerificationQueueCubit>(),
              reasonSuggestions:
                  reasonSuggestions ?? (flagEnabled(FeatureFlag.adminConsole) ? _configuredReasons : null),
            ),
          ),
        ),
      );
}

class _Queue extends StatelessWidget {
  const _Queue({required this.state, required this.kinds, required this.bulkEnabled, required this.decisions});

  final VerificationQueueState state;
  final List<VerificationKind> kinds;
  final bool bulkEnabled;
  final VerificationDecisions decisions;

  VerificationQueueCubit get _cubit => decisions.cubit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final notice = state.bulkNotice;
    return Column(
      children: [
        Expanded(
          child: PageBody(
            onRefresh: _cubit.reload,
            children: [
              PageHeader(
                icon: Icons.fact_check_outlined,
                title: l10n.adminPaymentVerificationsTitle,
                subtitle: l10n.adminPaymentVerificationsSubtitle,
              ),
              VerificationToolbar(cubit: _cubit, state: state, kinds: kinds),
              if (notice != null) VerificationBulkNotice(notice: notice),
              ..._content(l10n),
            ],
          ),
        ),
        if (state.selection.isNotEmpty) VerificationBulkBar(cubit: _cubit, state: state),
      ],
    );
  }

  List<Widget> _content(AppLocalizations l10n) {
    if (state.loadError != null) {
      return [InlineError(message: l10n.adminPaymentVerificationsLoadError, onRetry: _cubit.reload)];
    }
    if (state.rows.isEmpty) return [if (state.loading) const SkeletonLoader(lines: 4, height: 120) else _empty(l10n)];
    final visible = state.visibleRows;
    if (visible.isEmpty) return [_noMatch(l10n)];
    final selectable = bulkEnabled && state.status == SubmissionStatus.pending;
    return [
      if (selectable) _selectAll(l10n),
      ManagementRecordGrid(
        children: [
          for (final row in visible)
            VerificationCard(row: row, state: state, selectable: selectable, decisions: decisions),
        ],
      ),
    ];
  }

  Widget _empty(AppLocalizations l10n) => EmptyState(
        message: state.status == SubmissionStatus.pending
            ? l10n.adminPaymentVerificationsEmptyQueue
            : l10n.adminPaymentVerificationsEmptyStatus,
        icon: Icons.check_circle_outline,
      );

  Widget _noMatch(AppLocalizations l10n) => Gutter(
        vertical: 6,
        child: ManagementCallout(
          message: l10n.adminPaymentVerificationsNoMatch,
          icon: Icons.search_off,
          action: AppButton(
            label: l10n.adminPaymentVerificationsClearFilters,
            variant: AppButtonVariant.ghost,
            onPressed: _cubit.clearFilters,
          ),
        ),
      );

  Widget _selectAll(AppLocalizations l10n) => Gutter(
        child: Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            checked: state.allSelected,
            child: AppButton(
              key: const Key('verificationSelectAll'),
              label: l10n.adminConsoleBulkSelectAll,
              icon: state.allSelected ? Icons.check_box : Icons.check_box_outline_blank,
              variant: AppButtonVariant.ghost,
              onPressed: state.isDeciding ? null : _cubit.toggleAll,
            ),
          ),
        ),
      );
}
