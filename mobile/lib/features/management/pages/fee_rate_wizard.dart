import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/format/bn_format.dart';
import '../../../core/network/api_error_messages.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/pages/governance_widgets.dart';
import '../data/admin_repository.dart';
import '../domain/fee_rate_logic.dart';
import '../domain/fee_type_entities.dart';
import '../presentation/bloc/fee_rate_wizard_cubit.dart';
import '../presentation/fee_type_texts.dart';
import '../presentation/widgets/date_filter_field.dart';
import '../presentation/widgets/management_widgets.dart';

const _totalSteps = 3;

/// Three-step fee-rate wizard (flag fee_wizard): fee + new amount, effective
/// date (today to +365), confirm "old -> new". Mirrors Angular fee-rate-wizard.
class FeeRateWizard extends StatelessWidget {
  const FeeRateWizard({
    super.key,
    required this.repository,
    required this.fees,
    required this.hasOtherKinds,
    required this.onSaved,
    this.now = DateTime.now,
  });

  final AdminRepository repository;

  /// Active fees with one fixed amount; the others need the full form.
  final List<AdminFeeType> fees;
  final bool hasOtherKinds;
  final VoidCallback onSaved;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FeeRateWizardCubit(repository: repository, now: now),
      child: BlocConsumer<FeeRateWizardCubit, FeeRateWizardState>(
        listenWhen: (a, b) => !a.done && b.done,
        listener: (context, state) {
          showAppToast(context, AppLocalizations.of(context).feeWizardDone);
          onSaved();
        },
        builder: (context, state) => _Body(state: state, fees: fees, hasOtherKinds: hasOtherKinds, today: now()),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.fees, required this.hasOtherKinds, required this.today});

  final FeeRateWizardState state;
  final List<AdminFeeType> fees;
  final bool hasOtherKinds;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<FeeRateWizardCubit>();
    return Card(
      key: const Key('feeWizard'),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(l10n.feeWizardTitle, style: Theme.of(context).textTheme.titleMedium),
            if (state.done) ..._done(context, l10n, cubit) else ..._step(context, l10n, cubit),
          ],
        ),
      ),
    );
  }

  List<Widget> _done(BuildContext context, AppLocalizations l10n, FeeRateWizardCubit cubit) => [
        ManagementCallout(
          message: l10n.adminFeeSettingsWizardDone(_day(context, state.date)),
          icon: Icons.check_circle_outline,
        ),
        AppButton(
          key: const Key('feeWizardAgain'),
          label: l10n.adminFeeSettingsWizardAgain,
          variant: AppButtonVariant.secondary,
          onPressed: cubit.reset,
        ),
      ];

  List<Widget> _step(BuildContext context, AppLocalizations l10n, FeeRateWizardCubit cubit) => [
        Text(l10n.adminFeeSettingsWizardStep(govNumber(context, state.step), govNumber(context, _totalSteps))),
        ...switch (state.step) {
          1 => _feeStep(context, l10n, cubit),
          2 => _dateStep(context, l10n, cubit),
          _ => _confirmStep(context, l10n, cubit),
        },
        if (state.error case final error?)
          ManagementCallout(message: apiErrorMessage(l10n, error), icon: Icons.error_outline, error: true),
      ];

  String _money(BuildContext context, num value) => state.fee?.unit == FeeUnit.percent
      ? '${bnNumber(value, locale: govLang(context))}%'
      : taka(value, locale: govLang(context));

  String _day(BuildContext context, DateTime day) => bnDate(day, locale: govLang(context));

  List<Widget> _feeStep(BuildContext context, AppLocalizations l10n, FeeRateWizardCubit cubit) => [
        Text(l10n.feeWizardStepFee, style: Theme.of(context).textTheme.titleSmall),
        if (fees.isEmpty) Text(l10n.adminFeeSettingsWizardNoFees),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final fee in fees)
              ChoiceChip(
                key: Key('feeWizardFee_${fee.key}'),
                label: Text(feeTypeLabel(l10n, fee)),
                selected: state.key == fee.key,
                onSelected: (_) => cubit.selectKey(fee.key, fee: fee),
              ),
          ],
        ),
        if (hasOtherKinds) Text(l10n.adminFeeSettingsWizardOtherHint, style: Theme.of(context).textTheme.bodySmall),
        if (state.loadingHistory) const LinearProgressIndicator(),
        if (state.historyFailed) _historyFailed(l10n, cubit),
        if (state.blocked)
          ..._scheduled(context, l10n)
        else if (state.key != null && !state.loadingHistory && !state.historyFailed)
          ..._amount(context, l10n, cubit),
      ];

  Widget _historyFailed(AppLocalizations l10n, FeeRateWizardCubit cubit) => ManagementCallout(
        message: l10n.adminFeeSettingsWizardHistoryError,
        icon: Icons.error_outline,
        error: true,
        action: AppButton(
          key: const Key('feeWizardRetry'),
          label: l10n.adminFeeSettingsWizardRetry,
          variant: AppButtonVariant.ghost,
          onPressed: cubit.retryHistory,
        ),
      );

  List<Widget> _scheduled(BuildContext context, AppLocalizations l10n) {
    final next = state.scheduled;
    return [
      Text(l10n.feeWizardBlocked, key: const Key('feeWizardBlocked'), style: Theme.of(context).textTheme.titleSmall),
      if (next != null)
        ManagementCallout(
          message: l10n.adminFeeSettingsWizardScheduled(
              _money(context, next.value), govDate(context, next.startDate)),
        ),
    ];
  }

  List<Widget> _amount(BuildContext context, AppLocalizations l10n, FeeRateWizardCubit cubit) {
    final current = state.current;
    return [
      Text(current == null
          ? l10n.adminFeeSettingsWizardNoCurrent
          : l10n.adminFeeSettingsWizardCurrent(_money(context, current.value), govDate(context, current.startDate))),
      TextFormField(
        // Text and field stay in step when the wizard comes back to this step.
        key: const Key('feeWizardAmount'),
        initialValue: state.amountText,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9০-৯.,]'))],
        decoration: InputDecoration(
          labelText: l10n.feeWizardNewAmount,
          errorText: state.isSameAsCurrent
              ? l10n.adminFeeSettingsWizardSame
              : state.amountText.trim().isNotEmpty && state.amount == null
                  ? l10n.apiErrorInvalidInput
                  : null,
          errorMaxLines: 4,
        ),
        onChanged: cubit.setAmount,
      ),
      AppButton(
        key: const Key('feeWizardNext'),
        label: l10n.feeWizardNext,
        onPressed: state.canNext ? cubit.next : null,
      ),
    ];
  }

  List<Widget> _dateStep(BuildContext context, AppLocalizations l10n, FeeRateWizardCubit cubit) => [
        Text(l10n.feeWizardStepDate, style: Theme.of(context).textTheme.titleSmall),
        DateFilterField(
          key: const Key('feeWizardPickDate'),
          label: l10n.adminFeeSettingsWizardDateLabel,
          hint: l10n.feeWizardDateHint,
          value: isoDay(state.date),
          min: isoDay(today),
          max: isoDay(today.add(const Duration(days: feeWizardMaxDaysAhead))),
          clearable: false,
          onChanged: (day) => cubit.setDate(DateTime.parse(day)),
        ),
        _navigation(
          l10n,
          cubit,
          AppButton(key: const Key('feeWizardNext'), label: l10n.feeWizardNext, onPressed: cubit.next),
        ),
      ];

  List<Widget> _confirmStep(BuildContext context, AppLocalizations l10n, FeeRateWizardCubit cubit) {
    final current = state.current;
    final amount = _money(context, state.amount ?? 0);
    final day = _day(context, state.date);
    return [
      Text(l10n.feeWizardConfirmTitle, style: Theme.of(context).textTheme.titleSmall),
      if (state.fee case final fee?) Text(feeTypeLabel(l10n, fee)),
      Text(
        current == null
            ? l10n.adminFeeSettingsWizardSummaryNoOld(amount, day)
            : l10n.feeWizardConfirmText(_money(context, current.value), amount, day),
        key: const Key('feeWizardConfirmText'),
      ),
      _navigation(
        l10n,
        cubit,
        AppButton(
          key: const Key('feeWizardConfirm'),
          label: l10n.feeWizardConfirm,
          loading: state.saving,
          onPressed: cubit.confirm,
        ),
      ),
    ];
  }

  Widget _navigation(AppLocalizations l10n, FeeRateWizardCubit cubit, Widget forward) => Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        runSpacing: 8,
        children: [
          TextButton(onPressed: state.saving ? null : cubit.back, child: Text(l10n.feeWizardBack)),
          forward,
        ],
      );
}
