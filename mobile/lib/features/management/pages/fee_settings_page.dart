import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/feature_flags/feature_flag.dart';
import '../../../core/feature_flags/feature_flag_builder.dart' show flagEnabled;
import '../../../core/network/api_client.dart';
import '../../../core/network/api_error_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/pages/governance_widgets.dart';
import '../../governance/presentation/list_form_cubit.dart';
import '../../member/presentation/widgets/member_ui.dart';
import '../data/admin_repository.dart';
import '../data/fee_types_repository.dart';
import '../domain/fee_rate_logic.dart' show isoDay;
import '../domain/fee_type_entities.dart';
import '../presentation/bloc/fee_calculator_cubit.dart';
import '../presentation/bloc/fee_catalog_cubit.dart';
import '../presentation/fee_type_texts.dart';
import '../presentation/widgets/fee_calculator.dart';
import '../presentation/widgets/fee_type_card.dart';
import '../presentation/widgets/fee_version_form.dart';
import '../presentation/widgets/management_widgets.dart';
import 'fee_rate_wizard.dart';
import 'fee_type_form.dart';

/// Fee settings (Angular fee-settings): the catalogue of fees, their rates by
/// date, the guided rate change and a calculator.
class FeeSettingsPage extends StatelessWidget {
  const FeeSettingsPage({
    super.key,
    this.repository,
    this.feeTypes,
    this.wizardEnabled,
    this.initialKey,
    this.now = DateTime.now,
  });

  /// Test seams; the live repositories by default.
  final AdminRepository? repository;
  final FeeTypesRepository? feeTypes;

  /// Fee-rate wizard on top (fee_wizard); the flag when null.
  final bool? wizardEnabled;

  /// Fee preselected for a new rate (`?key=`).
  final String? initialKey;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final catalogue = feeTypes ?? FeeTypesRepository(apiClient: sl<ApiClient>());
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => FeeCatalogCubit(catalogue)..load()),
        BlocProvider(create: (_) => FeeCalculatorCubit(catalogue)),
      ],
      child: _FeeSettings(
        rates: repository ?? AdminRepository(apiClient: sl<ApiClient>()),
        catalogue: catalogue,
        isWizardOn: wizardEnabled ?? flagEnabled(FeatureFlag.feeWizard),
        initialKey: initialKey,
        now: now,
      ),
    );
  }
}

class _FeeSettings extends StatefulWidget {
  const _FeeSettings({
    required this.rates,
    required this.catalogue,
    required this.isWizardOn,
    required this.initialKey,
    required this.now,
  });

  final AdminRepository rates;
  final FeeTypesRepository catalogue;
  final bool isWizardOn;
  final String? initialKey;
  final DateTime Function() now;

  @override
  State<_FeeSettings> createState() => _FeeSettingsState();
}

class _FeeSettingsState extends State<_FeeSettings> {
  /// Fee waiting for a new rate: from the link or just created.
  late String? _rateKey = widget.initialKey;

  FeeCatalogCubit get _cubit => context.read<FeeCatalogCubit>();
  String get _today => isoDay(widget.now());

  Future<void> _openForm([AdminFeeType? editing]) async {
    _cubit.clearActionError();
    final key = await showFeeTypeForm(context, _cubit, editing: editing);
    if (key == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    if (editing == null) setState(() => _rateKey = key);
    showAppToast(context, editing == null ? l10n.adminFeeSettingsFeeTypeCreated : l10n.adminFeeSettingsFeeTypeUpdated);
  }

  /// Members lose sight of a switched-off fee, so payments already made for it
  /// are named first.
  Future<void> _toggle(AdminFeeType fee) async {
    final l10n = AppLocalizations.of(context);
    if (fee.isActive) {
      final isSure = await confirmDialog(
        context,
        title: l10n.adminFeeSettingsDeactivateConfirmTitle,
        message: l10n.adminFeeSettingsDeactivateConfirmMessage(govNumber(context, fee.paymentCount)),
        confirmLabel: l10n.adminFeeSettingsDeactivateConfirmButton,
        destructive: true,
      );
      if (!isSure || !mounted) return;
    }
    final isDone = await _cubit.toggle(fee);
    if (!mounted) return;
    final error = _cubit.state.actionError;
    if (isDone) {
      showAppToast(context, fee.isActive ? l10n.adminFeeSettingsFeeDeactivated : l10n.adminFeeSettingsFeeActivated);
    } else if (error != null) {
      showAppToast(context, apiErrorMessage(l10n, error), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<FeeCatalogCubit, ListFormState<FeeCatalog>>(
      builder: (context, state) => PageBody(
        onRefresh: _cubit.load,
        children: [
          PageHeader(
            icon: Icons.tune_rounded,
            title: l10n.adminFeeSettingsTitle,
            subtitle: l10n.adminFeeSettingsSubtitle,
          ),
          if (state.loadError != null)
            InlineError(message: l10n.adminFeeSettingsErrorsLoadFailed, onRetry: _cubit.load),
          if (state.data case final data?)
            ..._content(l10n, state, data)
          else if (state.loading)
            const SkeletonLoader(lines: 6),
        ],
      ),
    );
  }

  List<Widget> _content(AppLocalizations l10n, ListFormState<FeeCatalog> state, FeeCatalog data) => [
        Gutter(
          vertical: 6,
          child: Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              key: const Key('feeNew'),
              label: l10n.adminFeeSettingsNewFeeButton,
              onPressed: state.busy ? null : _openForm,
            ),
          ),
        ),
        _stats(l10n, data),
        if (widget.isWizardOn) ...[
          FeeRateWizard(
            repository: widget.rates,
            fees: [
              for (final fee in data.active)
                if (fee.calculation == FeeCalculation.fixed) fee,
            ],
            hasOtherKinds: data.active.any((fee) => fee.calculation != FeeCalculation.fixed),
            onSaved: _cubit.load,
            now: widget.now,
          ),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              // A fee waiting for its rate opens the tools where it is set.
              key: ValueKey('feeAdvanced_$_rateKey'),
              initiallyExpanded: _rateKey != null,
              title: Text(l10n.feeWizardAdvanced),
              subtitle: Text(l10n.adminFeeSettingsWizardAdvancedHint),
              children: _tools(l10n, state, data),
            ),
          ),
        ] else
          ..._tools(l10n, state, data),
      ];

  Widget _stats(AppLocalizations l10n, FeeCatalog data) {
    final tones = AppTones.of(context);
    return ManagementStatSummary(
      stats: [
        ManagementStat(
          label: l10n.adminFeeSettingsStatsActiveFees,
          value: govNumber(context, data.active.length),
          icon: Icons.layers_outlined,
          accent: tones.success.color,
        ),
        ManagementStat(
          label: l10n.adminFeeSettingsInactive,
          value: govNumber(context, data.inactiveCount),
          icon: Icons.block_outlined,
        ),
        ManagementStat(
          label: l10n.adminFeeSettingsNoVersion,
          value: govNumber(context, data.missingRateCount),
          icon: Icons.warning_amber_rounded,
          accent: data.missingRateCount > 0 ? tones.warning.color : null,
        ),
      ],
    );
  }

  List<Widget> _tools(AppLocalizations l10n, ListFormState<FeeCatalog> state, FeeCatalog data) => [
        SectionTitle(l10n.adminFeeSettingsAddVersion),
        FeeVersionForm(
          key: ValueKey('feeVersion_$_rateKey'),
          cubit: _cubit,
          fees: data.active,
          isBusy: state.busy,
          today: _today,
          initialKey: _rateKey,
        ),
        SectionTitle(l10n.adminFeeSettingsCalculatorTitle),
        FeeCalculator(fees: data.fees),
        SectionTitle(l10n.adminFeeSettingsTableTitle),
        Gutter(
          vertical: 6,
          child: TextField(
            key: const Key('feeSearch'),
            decoration: InputDecoration(
              labelText: l10n.adminFeeSettingsTableSearchPlaceholder,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: _cubit.search,
          ),
        ),
        if (data.fees.isEmpty) EmptyState(icon: Icons.tune_rounded, message: l10n.adminFeeSettingsNoSettings),
        for (final group in FeeGroup.values) ..._group(l10n, state, group, data.visible(group)),
      ];

  List<Widget> _group(
    AppLocalizations l10n,
    ListFormState<FeeCatalog> state,
    FeeGroup group,
    List<AdminFeeType> fees,
  ) =>
      [
        if (fees.isNotEmpty) ...[
          SectionTitle(feeGroupLabel(l10n, group)),
          ManagementRecordGrid(
            children: [
              for (final fee in fees)
                FeeTypeCard(
                  key: ValueKey(fee.key),
                  fee: fee,
                  repository: widget.catalogue,
                  today: _today,
                  onToggle: state.busy ? null : () => _toggle(fee),
                  onEdit: () => _openForm(fee),
                ),
            ],
          ),
        ],
      ];
}
